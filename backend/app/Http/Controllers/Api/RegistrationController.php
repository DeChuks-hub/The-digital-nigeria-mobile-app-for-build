<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Models\User;
use App\Models\RegistrationTier;
use App\Services\PaystackService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class RegistrationController extends Controller
{
    protected $paystack;

    public function __construct(PaystackService $paystack)
    {
        $this->paystack = $paystack;
    }

    /**
     * Get all registration tiers
     */
    public function getTiers()
    {
        $tiers = RegistrationTier::where('is_active', true)->get();

        return response()->json([
            'success' => true,
            'data' => $tiers
        ]);
    }

    /**
     * Initialize payment
     */
    public function initializePayment(Request $request)
    {
        try {
            $validator = Validator::make($request->all(), [
                'email' => 'required|email',
                'full_name' => 'required|string',
            ]);

            if ($validator->fails()) {
                \Log::error('Payment initialization validation failed', [
                    'errors' => $validator->errors()->toArray(),
                    'input' => $request->except('password')
                ]);
                return response()->json([
                    'success' => false,
                    'message' => 'Please provide all required information',
                    'errors' => $validator->errors()
                ], 422);
            }

            // Check if user exists and is registered
            $user = User::where('email', $request->email)->first();
            if (!$user) {
                \Log::error('User not found for payment initialization', ['email' => $request->email]);
                return response()->json([
                    'success' => false,
                    'message' => 'User not found. Please register first.'
                ], 404);
            }

            \Log::info('Payment initialization attempt', [
                'email' => $request->email,
                'user_id' => $user->id,
                'tier' => $user->tier,
                'full_name' => $request->full_name,
            ]);

            // Check if user already has verified payment
            if ($user->payment_verified) {
                \Log::warning('User already has verified payment', ['email' => $request->email]);
                return response()->json([
                    'success' => false,
                    'message' => 'Payment already verified for this account.'
                ], 400);
            }

            // Get tier details
            $tier = RegistrationTier::where('name', $user->tier)->first();

            if (!$tier) {
                \Log::error('Invalid tier selected', ['tier' => $user->tier]);
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid registration tier selected'
                ], 404);
            }

            if ($tier->isFull()) {
                \Log::warning('Tier is full', ['tier' => $user->tier]);
                return response()->json([
                    'success' => false,
                    'message' => 'Sorry, this tier is fully booked. Please select another tier.'
                ], 400);
            }

            // Update user info if needed
            if ($request->has('full_name')) {
                $user->update([
                    'full_name' => $request->full_name,
                ]);
            }

            \Log::info('User details for payment', [
                'user_id' => $user->id,
                'email' => $user->email,
                'tier' => $user->tier,
                'full_name' => $user->full_name,
            ]);

            // Initialize Paystack payment
            $amount = (int)($tier->price * 100); // Convert to kobo as integer
            $reference = 'DN2025_' . time() . '_' . $user->id;

            $paystackData = [
                'email' => $request->email,
                'amount' => $amount,
                'reference' => $reference,
                'metadata' => [
                    'user_id' => $user->id,
                    'tier' => $user->tier,
                    'full_name' => $request->full_name,
                ]
            ];

            \Log::info('Initializing Paystack transaction', [
                'data' => $paystackData,
                'tier_price' => $tier->price,
                'user_id' => $user->id
            ]);

            $paystackResponse = $this->paystack->initializeTransaction($paystackData);

            if (!$paystackResponse['success'] || !isset($paystackResponse['data']['authorization_url'])) {
                \Log::error('Paystack initialization failed or missing URL', [
                    'response' => $paystackResponse,
                    'user_id' => $user->id
                ]);
                return response()->json([
                    'success' => false,
                    'message' => 'Failed to initialize payment with Paystack. Please check your connection and try again.',
                    'error' => $paystackResponse['message'] ?? 'Paystack service unavailable'
                ], 500);
            }

            // Create payment record
            Payment::create([
                'user_id' => $user->id,
                'reference' => $reference,
                'amount' => $tier->price,
                'currency' => 'NGN',
                'status' => 'pending',
                'tier' => $user->tier,
                'metadata' => [
                    'paystack_reference' => $paystackResponse['data']['reference'] ?? $reference
                ]
            ]);

            \Log::info('Payment initialized successfully', [
                'user_id' => $user->id,
                'reference' => $reference
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Payment initialized successfully',
                'data' => [
                    'authorization_url' => $paystackResponse['data']['authorization_url'],
                    'access_code' => $paystackResponse['data']['access_code'],
                    'reference' => $reference,
                ]
            ]);
        } catch (\Exception $e) {
            \Log::error('Payment initialization exception', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'An error occurred while initializing payment. Please try again.',
                'debug' => config('app.debug') ? $e->getMessage() : null
            ], 500);
        }
    }

    /**
     * Verify payment
     */
    public function verifyPayment(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'reference' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Reference is required',
                'errors' => $validator->errors()
            ], 422);
        }

        // Find payment
        $payment = Payment::where('reference', $request->reference)->first();

        if (!$payment) {
            return response()->json([
                'success' => false,
                'message' => 'Payment not found'
            ], 404);
        }

        // Verify with Paystack
        $verification = $this->paystack->verifyTransaction($request->reference);

        if (!$verification['success']) {
            return response()->json([
                'success' => false,
                'message' => 'Payment verification failed',
                'error' => $verification['message'] ?? 'Unknown error'
            ], 400);
        }

        $paystackData = $verification['data'];

        if ($paystackData['status'] === 'success') {
            // Mark payment as successful
            $payment->markAsSuccess();
            $payment->update([
                'payment_method' => $paystackData['channel'] ?? 'card',
                'metadata' => array_merge($payment->metadata ?? [], [
                    'paystack_response' => $paystackData
                ])
            ]);

            // Activate user account
            $user = $payment->user;
            $user->activateAccount();
            $user->generateQRCode();

            // Increment tier count
            $tier = RegistrationTier::where('name', $payment->tier)->first();
            if ($tier) {
                $tier->incrementCount();
            }

            // Generate JWT token for auto-login
            $token = auth()->login($user);

            return response()->json([
                'success' => true,
                'message' => 'Payment verified successfully',
                'data' => [
                    'payment_status' => 'success',
                    'token' => $token,
                    'user' => [
                        'id' => $user->id,
                        'full_name' => $user->full_name,
                        'email' => $user->email,
                        'tier' => $user->tier,
                        'qr_code' => $user->qr_code,
                        'status' => $user->status,
                    ]
                ]
            ]);
        } else {
            $payment->markAsFailed();

            return response()->json([
                'success' => false,
                'message' => 'Payment was not successful',
                'data' => [
                    'payment_status' => 'failed'
                ]
            ], 400);
        }
    }
}
