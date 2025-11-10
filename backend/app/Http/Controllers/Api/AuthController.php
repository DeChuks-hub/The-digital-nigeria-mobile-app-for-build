<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\RegistrationToken;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    /**
     * Login user
     */
    public function login(Request $request)
    {
        try {
            \Log::info('Login attempt', ['email' => $request->email]);

            $validator = Validator::make($request->all(), [
                'email' => 'required|email',
                'password' => 'required|string|min:6',
            ]);

            if ($validator->fails()) {
                \Log::error('Login validation failed', ['errors' => $validator->errors()->toArray()]);
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error',
                    'errors' => $validator->errors()
                ], 422);
            }

            // Find user by email
            $user = User::where('email', $request->email)->first();

            if (!$user) {
                \Log::warning('Login failed - user not found', ['email' => $request->email]);
                return response()->json([
                    'success' => false,
                    'message' => 'No account found with this email address'
                ], 401);
            }

            // Check password
            if (!\Hash::check($request->password, $user->password)) {
                \Log::warning('Login failed - invalid password', ['email' => $request->email]);
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid password'
                ], 401);
            }

            // Check if account is active
            if ($user->status === 'pending') {
                \Log::warning('Login failed - pending account', ['email' => $request->email]);
                return response()->json([
                    'success' => false,
                    'message' => 'Your account is pending payment verification. Please complete your payment first.'
                ], 403);
            }

            if ($user->status === 'inactive') {
                \Log::warning('Login failed - inactive account', ['email' => $request->email]);
                return response()->json([
                    'success' => false,
                    'message' => 'Your account is inactive. Please contact support.'
                ], 403);
            }

            // Create Sanctum token
            $token = $user->createToken('auth-token')->plainTextToken;

            \Log::info('Login successful', ['user_id' => $user->id]);

            return response()->json([
                'success' => true,
                'message' => 'Login successful',
                'data' => [
                    'token' => $token,
                    'user' => [
                        'id' => $user->id,
                        'full_name' => $user->full_name,
                        'email' => $user->email,
                        'tier' => $user->tier,
                        'qr_code' => $user->qr_code,
                        'status' => $user->status,
                        'payment_verified' => $user->payment_verified,
                    ]
                ]
            ]);
        } catch (\Exception $e) {
            \DB::rollback(); // Ensure transaction is rolled back on any error
            \Log::error('Registration exception', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Registration failed. Please try again.',
                'debug' => config('app.debug') ? $e->getMessage() : null
            ], 500);
        }
    }

    /**
     * Register new user - REQUIRES PAYMENT OR TOKEN
     * This endpoint should NOT create users without payment verification
     */
    public function register(Request $request)
    {
        try {
            // Log incoming request for debugging
            \Log::info('Registration attempt', [
                'email' => $request->email,
                'has_tier' => $request->has('tier'),
                'tier_value' => $request->tier,
                'has_token' => $request->has('registration_token'),
            ]);

            $validator = Validator::make($request->all(), [
                'full_name' => 'required|string|max:255',
                'email' => 'required|string|email|max:255|unique:users',
                'password' => 'required|string|min:6',
                'tier' => $request->has('registration_token') ? 'nullable|string' : 'required|string|in:VIP,Delegate,Visitor',
                'registration_token' => 'nullable|string',
                'payment_reference' => 'nullable|string', // Allow payment reference
            ]);

            if ($validator->fails()) {
                \Log::error('Registration validation failed', [
                    'errors' => $validator->errors()->toArray(),
                    'input' => $request->except(['password'])
                ]);

                return response()->json([
                    'success' => false,
                    'message' => 'Validation error',
                    'errors' => $validator->errors(),
                    'debug' => [
                        'received_fields' => array_keys($request->all()),
                        'full_name' => $request->full_name,
                        'email' => $request->email,
                        'tier' => $request->tier,
                    ]
                ], 422);
            }

            // CRITICAL: Prevent user creation without payment or valid token
            if (!$request->registration_token && !$request->payment_reference) {
                \Log::warning('Registration blocked - No payment or token', [
                    'email' => $request->email,
                ]);
                
                return response()->json([
                    'success' => false,
                    'message' => 'Payment required. Please complete payment before registration.',
                    'error_code' => 'PAYMENT_REQUIRED'
                ], 402); // Payment Required status code
            }

            // Check if using registration token
            $tier = $request->tier;
            if ($request->registration_token) {
                $regToken = RegistrationToken::where('token', $request->registration_token)->first();

                if (!$regToken || !$regToken->isValid()) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Invalid or expired registration token'
                    ], 400);
                }

                $tier = $regToken->tier;
            }

            // Use database transaction to ensure all operations succeed or none do
            \DB::beginTransaction();

            try {
                // Create user
                $user = User::create([
                    'full_name' => $request->full_name,
                    'email' => $request->email,
                    'password' => Hash::make($request->password),
                    'tier' => $tier,
                    'registration_token' => $request->registration_token,
                    'status' => $request->registration_token ? 'active' : 'pending',
                    'payment_verified' => $request->registration_token ? true : false,
                ]);

                // Generate QR code
                $user->generateQRCode();

                // Mark token as used if applicable
                if ($request->registration_token) {
                    $regToken->markAsUsed($user->id);
                }

                // Create Sanctum token
                $token = $user->createToken('auth-token')->plainTextToken;

                // Commit transaction only if everything succeeds
                \DB::commit();

                \Log::info('Registration successful', ['user_id' => $user->id]);

                return response()->json([
                    'success' => true,
                    'message' => 'Registration successful',
                    'data' => [
                        'token' => $token,
                        'user' => [
                            'id' => $user->id,
                            'full_name' => $user->full_name,
                            'email' => $user->email,
                            'tier' => $user->tier,
                            'qr_code' => $user->qr_code,
                            'status' => $user->status,
                            'payment_verified' => $user->payment_verified,
                        ]
                    ]
                ], 201);

            } catch (\Exception $e) {
                // Rollback transaction on any error
                \DB::rollBack();
                throw $e;
            }

        } catch (\Exception $e) {
            // Ensure rollback even in outer exception
            \DB::rollBack();
            
            \Log::error('Registration exception', [
                'message' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Registration failed: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * QR Code Login
     */
    public function qrLogin(Request $request)
    {
        try {
            \Log::info('QR login attempt', ['qr_code' => substr($request->qr_code ?? '', 0, 10) . '...']);

            $validator = Validator::make($request->all(), [
                'qr_code' => 'required|string',
            ]);

            if ($validator->fails()) {
                \Log::error('QR login validation failed', ['errors' => $validator->errors()->toArray()]);
                return response()->json([
                    'success' => false,
                    'message' => 'QR code is required',
                    'errors' => $validator->errors()
                ], 422);
            }

            $user = User::where('qr_code', $request->qr_code)->first();

            if (!$user) {
                \Log::warning('QR login failed - invalid QR code');
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid QR code. Please scan a valid badge.'
                ], 404);
            }

            if ($user->status !== 'active') {
                \Log::warning('QR login failed - account not active', [
                    'user_id' => $user->id,
                    'status' => $user->status
                ]);
                return response()->json([
                    'success' => false,
                    'message' => 'Account is not active. Please complete payment verification.'
                ], 403);
            }

            // Create Sanctum token
            $token = $user->createToken('auth-token')->plainTextToken;

            \Log::info('QR login successful', ['user_id' => $user->id]);

            return response()->json([
                'success' => true,
                'message' => 'QR login successful',
                'data' => [
                    'token' => $token,
                    'user' => [
                        'id' => $user->id,
                        'full_name' => $user->full_name,
                        'email' => $user->email,
                        'tier' => $user->tier,
                        'qr_code' => $user->qr_code,
                        'status' => $user->status,
                        'payment_verified' => $user->payment_verified,
                    ]
                ]
            ]);
        } catch (\Exception $e) {
            \Log::error('QR login exception', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'QR login failed. Please try again.',
                'debug' => config('app.debug') ? $e->getMessage() : null
            ], 500);
        }
    }

    /**
     * Forgot Password
     */
    public function forgotPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('email', $request->email)->first();

        if (!$user) {
            // Don't reveal if email exists or not for security
            return response()->json([
                'success' => true,
                'message' => 'If your email is registered, you will receive a password reset link.'
            ]);
        }

        // Generate reset token
        $token = Str::random(64);
        
        \DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $request->email],
            [
                'token' => Hash::make($token),
                'created_at' => now()
            ]
        );

        // Send email (you can customize this)
        // Mail::to($user->email)->send(new ResetPasswordMail($token));

        return response()->json([
            'success' => true,
            'message' => 'Password reset instructions sent to your email',
            'data' => [
                'reset_token' => $token // Remove this in production, only for testing
            ]
        ]);
    }

    /**
     * Validate Registration Token
     */
    public function validateToken(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'token' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Token is required',
                'errors' => $validator->errors()
            ], 422);
        }

        $regToken = RegistrationToken::where('token', $request->token)->first();

        if (!$regToken) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid token'
            ], 404);
        }

        if (!$regToken->isValid()) {
            return response()->json([
                'success' => false,
                'message' => 'Token has expired or already been used'
            ], 400);
        }

        return response()->json([
            'success' => true,
            'message' => 'Token is valid',
            'data' => [
                'tier' => $regToken->tier,
                'expires_at' => $regToken->expires_at,
            ]
        ]);
    }

    /**
     * Get authenticated user
     */
    public function me(Request $request)
    {
        $user = $request->user();
        
        return response()->json([
            'success' => true,
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'full_name' => $user->full_name,
                    'email' => $user->email,
                    'tier' => $user->tier,
                    'qr_code' => $user->qr_code,
                    'phone' => $user->phone,
                    'company' => $user->company,
                    'job_title' => $user->job_title,
                    'status' => $user->status,
                    'payment_verified' => $user->payment_verified,
                ]
            ]
        ]);
    }

    /**
     * Logout
     */
    public function logout(Request $request)
    {
        // Revoke current token
        $request->user()->currentAccessToken()->delete();
        
        return response()->json([
            'success' => true,
            'message' => 'Successfully logged out'
        ]);
    }
}
