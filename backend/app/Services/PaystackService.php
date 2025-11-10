<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;

class PaystackService
{
    protected $secretKey;
    protected $publicKey;
    protected $baseUrl;

    public function __construct()
    {
        $this->secretKey = config('services.paystack.secret_key');
        $this->publicKey = config('services.paystack.public_key');
        $this->baseUrl = config('services.paystack.payment_url', 'https://api.paystack.co');

        \Log::info('PaystackService initialized', [
            'has_secret_key' => !empty($this->secretKey),
            'has_public_key' => !empty($this->publicKey),
            'base_url' => $this->baseUrl,
        ]);
    }

    /**
     * Initialize a transaction
     */
    public function initializeTransaction($data)
    {
        try {
            \Log::info('Paystack initializeTransaction called', ['data' => $data]);

            // Validate required fields
            if (empty($data['email']) || empty($data['amount'])) {
                \Log::error('Missing required Paystack fields', ['data' => $data]);
                return [
                    'success' => false,
                    'message' => 'Email and amount are required',
                ];
            }

            // Ensure amount is an integer (kobo)
            $data['amount'] = (int)$data['amount'];

            $url = $this->baseUrl . '/transaction/initialize';
            
            \Log::info('Making Paystack request', [
                'url' => $url,
                'data' => $data,
                'has_secret_key' => !empty($this->secretKey),
            ]);

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->secretKey,
                'Content-Type' => 'application/json',
                'Accept' => 'application/json',
            ])
            ->withOptions([
                'verify' => false,
                'timeout' => 30,
            ])
            ->post($url, $data);

            $statusCode = $response->status();
            $responseBody = $response->body();
            $responseJson = $response->json();

            \Log::info('Paystack raw response', [
                'status' => $statusCode,
                'body' => $responseBody,
                'json' => $responseJson,
            ]);

            if ($response->successful() && isset($responseJson['status']) && $responseJson['status'] === true) {
                \Log::info('Paystack initialization successful', [
                    'reference' => $responseJson['data']['reference'] ?? 'N/A',
                ]);
                return [
                    'success' => true,
                    'data' => $responseJson['data'] ?? null,
                    'message' => $responseJson['message'] ?? 'Authorization URL created',
                ];
            } else {
                \Log::error('Paystack initialization failed', [
                    'status' => $statusCode,
                    'response' => $responseJson,
                ]);
                return [
                    'success' => false,
                    'message' => $responseJson['message'] ?? 'Paystack request failed',
                    'data' => null,
                ];
            }
        } catch (\Exception $e) {
            \Log::error('Paystack initializeTransaction exception', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'data' => $data,
            ]);
            return [
                'success' => false,
                'message' => 'Connection error: ' . $e->getMessage(),
            ];
        }
    }

    /**
     * Verify a transaction
     */
    public function verifyTransaction($reference)
    {
        try {
            $httpClient = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->secretKey,
            ]);

            // Disable SSL verification for local development
            if (app()->environment('local')) {
                $httpClient = $httpClient->withOptions(['verify' => false]);
            }

            $response = $httpClient->get($this->baseUrl . '/transaction/verify/' . $reference, [
                'verify' => false,
            ]);

            return [
                'success' => $response->successful(),
                'data' => $response->json()['data'] ?? null,
                'message' => $response->json()['message'] ?? null,
            ];
        } catch (\Exception $e) {
            return [
                'success' => false,
                'message' => $e->getMessage(),
            ];
        }
    }

    /**
     * Get transaction details
     */
    public function getTransaction($id)
    {
        try {
            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->secretKey,
            ])->withOptions(['verify' => false])->get($this->baseUrl . '/transaction/' . $id);

            return [
                'success' => $response->successful(),
                'data' => $response->json()['data'] ?? null,
            ];
        } catch (\Exception $e) {
            return [
                'success' => false,
                'message' => $e->getMessage(),
            ];
        }
    }

    /**
     * List transactions
     */
    public function listTransactions($perPage = 50, $page = 1)
    {
        try {
            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->secretKey,
            ])->get($this->baseUrl . '/transaction', [
                'perPage' => $perPage,
                'page' => $page,
            ]);

            return [
                'success' => $response->successful(),
                'data' => $response->json()['data'] ?? null,
            ];
        } catch (\Exception $e) {
            return [
                'success' => false,
                'message' => $e->getMessage(),
            ];
        }
    }
}
