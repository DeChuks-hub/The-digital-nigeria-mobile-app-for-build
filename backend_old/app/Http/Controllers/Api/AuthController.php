<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\RegistrationToken;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Tymon\JWTAuth\Facades\JWTAuth;

class AuthController extends Controller
{
    /**
     * Login user
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'password' => 'required|string|min:6',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        $credentials = $request->only('email', 'password');

        if (!$token = auth()->attempt($credentials)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid email or password'
            ], 401);
        }

        $user = auth()->user();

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
    }

    /**
     * Register new user
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'full_name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6',
            'tier' => 'nullable|in:VIP,Delegate,Visitor',
            'token' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Check if using registration token
        $tier = $request->tier;
        if ($request->token) {
            $regToken = RegistrationToken::where('token', $request->token)->first();
            
            if (!$regToken || !$regToken->isValid()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid or expired registration token'
                ], 400);
            }
            
            $tier = $regToken->tier;
        }

        // Create user
        $user = User::create([
            'full_name' => $request->full_name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'tier' => $tier,
            'registration_token' => $request->token,
            'status' => $request->token ? 'active' : 'pending',
            'payment_verified' => $request->token ? true : false,
        ]);

        // Generate QR code
        $user->generateQRCode();

        // Mark token as used if applicable
        if ($request->token) {
            $regToken->markAsUsed($user->id);
        }

        // Generate JWT token
        $token = auth()->login($user);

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
    }

    /**
     * QR Code Login
     */
    public function qrLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'qr_code' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'QR code is required',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('qr_code', $request->qr_code)->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid QR code'
            ], 404);
        }

        if ($user->status !== 'active') {
            return response()->json([
                'success' => false,
                'message' => 'Account is not active. Please complete payment.'
            ], 403);
        }

        $token = auth()->login($user);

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
    public function me()
    {
        $user = auth()->user();
        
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
    public function logout()
    {
        auth()->logout();
        
        return response()->json([
            'success' => true,
            'message' => 'Successfully logged out'
        ]);
    }
}
