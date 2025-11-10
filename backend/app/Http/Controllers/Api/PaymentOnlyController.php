<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\RegistrationTier;
use App\Services\PaystackService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class PaymentOnlyController extends Controller
{
    protected $paystack;

    public function __construct(PaystackService $paystack)
    {
        $this->paystack = $paystack;
    }

    /**
     * Initialize payment WITHOUT creating user
     */
    public function initializePaymentOnly(Request $request)
    {
        try {
            $validator = Validator::make($request->all(), [
                'email' => 'required|email',
                'full_name' => 'required|string',
                'tier' => 'required|in:VIP,Delegate,Visitor',
                'amount' => 'required|integer',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation failed',
                    'errors' => $validator->errors()
                ], 422);
            }

            $reference = 'DN2025_' . time() . '_' . md5($request->email);

            \Log::info('Initializing payment-only', [
                'email' => $request->email,
                'tier' => $request->tier,
                'amount' => $request->amount,
                'reference' => $reference,
            ]);

            $paystackResponse = $this->paystack->initializeTransaction([
                'email' => $request->email,
                'amount' => $request->amount,
                'reference' => $reference,
                'callback_url' => env('APP_URL') . '/api/v1/payment/verify?reference=' . $reference,
                'metadata' => [
                    'full_name' => $request->full_name,
                    'tier' => $request->tier,
                    'email' => $request->email,
                ]
            ]);

            if (!$paystackResponse['success'] || !isset($paystackResponse['data']['authorization_url'])) {
                \Log::error('Paystack initialization failed', [
                    'response' => $paystackResponse,
                ]);
                return response()->json([
                    'success' => false,
                    'message' => 'Failed to initialize payment. Please try again.',
                ], 500);
            }

            \Log::info('Payment-only initialized successfully', [
                'reference' => $reference,
                'url' => $paystackResponse['data']['authorization_url'],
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
            \Log::error('Payment-only initialization exception', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'An error occurred: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Verify payment and THEN create user
     */
    public function verifyAndCreateUser(Request $request)
    {
        try {
            $reference = $request->query('reference') ?? $request->reference;

            if (!$reference) {
                return response()->json([
                    'success' => false,
                    'message' => 'Payment reference is required'
                ], 400);
            }

            \Log::info('Verifying payment before user creation', ['reference' => $reference]);

            // Verify payment with Paystack
            $verification = $this->paystack->verifyTransaction($reference);

            if (!$verification['success'] || $verification['data']['status'] !== 'success') {
                \Log::error('Payment verification failed', [
                    'reference' => $reference,
                    'verification' => $verification
                ]);
                return response()->json([
                    'success' => false,
                    'message' => 'Payment verification failed'
                ], 400);
            }

            $paymentData = $verification['data'];
            $metadata = $paymentData['metadata'];

            // NOW create the user after successful payment
            $user = \App\Models\User::create([
                'full_name' => $metadata['full_name'],
                'email' => $metadata['email'],
                'password' => \Hash::make('temp_' . uniqid()),
                'tier' => $metadata['tier'],
                'status' => 'active',
                'payment_verified' => true,
            ]);

            $user->generateQRCode();

            // Create payment record
            \App\Models\Payment::create([
                'user_id' => $user->id,
                'reference' => $reference,
                'amount' => $paymentData['amount'] / 100,
                'currency' => $paymentData['currency'],
                'status' => 'success',
                'tier' => $metadata['tier'],
                'metadata' => $paymentData,
            ]);

            \Log::info('User created after successful payment', [
                'user_id' => $user->id,
                'email' => $user->email,
            ]);

            // Redirect to login page
            return redirect(env('FRONTEND_URL', 'http://localhost') . '/login?payment=success&email=' . $user->email);
        } catch (\Exception $e) {
            \Log::error('Verify and create user exception', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return redirect(env('FRONTEND_URL', 'http://localhost') . '/login?payment=failed');
        }
    }
}
