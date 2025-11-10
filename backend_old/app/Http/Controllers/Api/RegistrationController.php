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
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'tier' => 'required|in:VIP,Delegate,Visitor',
            'full_name' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Get tier details
        $tier = RegistrationTier::where('name', $request->tier)->first();

        if (!$tier) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid tier selected'
            ], 404);
        }

        if ($tier->isFull()) {
            return response()->json([
                'success' => false,
                'message' => 'This tier is fully booked'
            ], 400);
        }

        // Create pending user if not exists
        $user = User::firstOrCreate(
            ['email' => $request->email],
            [
                'full_name' => $request->full_name,
                'password' => \Hash::make(\Str::random(16)),
                'tier' => $request->tier,
                'status' => 'pending',
            ]
        );

        // Initialize Paystack payment
        $amount = $tier->price * 100; // Convert to kobo
        $reference = 'DN2025_' . time() . '_' . $user->id;

        $paystackResponse = $this->paystack->initializeTransaction([
            'email' => $request->email,
            'amount' => $amount,
            'reference' => $reference,
            'metadata' => [
                'user_id' => $user->id,
                'tier' => $request->tier,
                'full_name' => $request->full_name,
            ]
        ]);

        if (!$paystackResponse['success']) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to initialize payment',
                'error' => $paystackResponse['message'] ?? 'Unknown error'
            ], 500);
        }

        // Create payment record
        Payment::create([
            'user_id' => $user->id,
            'reference' => $reference,
            'amount' => $tier->price,
            'currency' => 'NGN',
            'status' => 'pending',
            'tier' => $request->tier,
            'metadata' => [
                'paystack_reference' => $paystackResponse['data']['reference'] ?? $reference
            ]
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Payment initialized',
            'data' => [
                'authorization_url' => $paystackResponse['data']['authorization_url'],
                'access_code' => $paystackResponse['data']['access_code'],
                'reference' => $reference,
            ]
        ]);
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
