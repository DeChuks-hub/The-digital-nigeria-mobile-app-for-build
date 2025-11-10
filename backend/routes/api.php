<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\RegistrationController;
use App\Http\Controllers\Api\PaymentOnlyController;
use App\Http\Controllers\Api\UserController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

// Public routes
Route::prefix('v1')->group(function () {
    
    // Authentication
    Route::prefix('auth')->group(function () {
        Route::post('/login', [AuthController::class, 'login']);
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/qr-login', [AuthController::class, 'qrLogin']);
        Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
        Route::post('/validate-token', [AuthController::class, 'validateToken']);
    });

    // Registration & Payment
    Route::prefix('registration')->group(function () {
        Route::get('/tiers', [RegistrationController::class, 'getTiers']);
        Route::post('/initialize-payment', [RegistrationController::class, 'initializePayment']);
        Route::post('/initialize-payment-only', [PaymentOnlyController::class, 'initializePaymentOnly']);
        Route::post('/verify-payment', [RegistrationController::class, 'verifyPayment']);
    });
    
    // Payment verification and user creation
    Route::prefix('payment')->group(function () {
        Route::get('/verify', [PaymentOnlyController::class, 'verifyAndCreateUser']);
    });
});

// Protected routes (require authentication)
Route::prefix('v1')->middleware('auth:sanctum')->group(function () {
    
    // User
    Route::prefix('user')->group(function () {
        Route::get('/profile', [AuthController::class, 'me']);
        Route::post('/update', [UserController::class, 'update']);
        Route::post('/logout', [AuthController::class, 'logout']);
    });
});
