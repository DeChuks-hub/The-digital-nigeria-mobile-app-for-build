# Digital Nigeria 2025 - API & Database Integration Guide

## 📋 Overview

This guide explains how to connect the Digital Nigeria mobile app to your backend API and database.

## 🗄️ Database Schema

### Required Tables

#### 1. **users** table
```sql
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    tier ENUM('VIP', 'Delegate', 'Visitor') NULL,
    registration_token VARCHAR(100) UNIQUE NULL,
    qr_code VARCHAR(255) UNIQUE NULL,
    email_verified_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

#### 2. **registration_tiers** table
```sql
CREATE TABLE registration_tiers (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'NGN',
    benefits JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Insert default tiers
INSERT INTO registration_tiers (name, price, benefits) VALUES
('VIP', 500000.00, '["Front-row seating at all sessions", "Exclusive VIP lounge access", "Private networking dinner", "Premium event materials", "Priority speaker meet & greet", "VIP certificate of attendance"]'),
('Delegate', 150000.00, '["Access to all conference sessions", "Networking opportunities", "Conference materials", "Certificate of attendance", "Exhibition hall access"]'),
('Visitor', 10000.00, '["Access to selected sessions", "Exhibition hall access", "Basic conference materials", "Certificate of attendance"]');
```

#### 3. **payments** table
```sql
CREATE TABLE payments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    reference VARCHAR(255) UNIQUE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'NGN',
    status ENUM('pending', 'success', 'failed') DEFAULT 'pending',
    payment_method VARCHAR(50) DEFAULT 'paystack',
    tier VARCHAR(50),
    metadata JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

#### 4. **password_resets** table
```sql
CREATE TABLE password_resets (
    email VARCHAR(255) NOT NULL,
    token VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (email)
);
```

#### 5. **registration_tokens** table
```sql
CREATE TABLE registration_tokens (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    token VARCHAR(100) UNIQUE NOT NULL,
    tier VARCHAR(50) NOT NULL,
    used_by BIGINT NULL,
    used_at TIMESTAMP NULL,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (used_by) REFERENCES users(id) ON DELETE SET NULL
);
```

## 🔌 Backend API Endpoints

### Authentication Endpoints

#### 1. **Login** - `POST /api/v1/auth/login`
**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123",
  "remember_me": true
}
```

**Response (Success):**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "full_name": "John Doe",
      "email": "user@example.com",
      "tier": "Delegate",
      "qr_code": "DN2025-123456"
    }
  }
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Invalid credentials",
  "errors": {
    "email": ["The provided credentials are incorrect."]
  }
}
```

#### 2. **Register** - `POST /api/v1/auth/register`
**Request:**
```json
{
  "full_name": "John Doe",
  "email": "user@example.com",
  "password": "password123",
  "tier": "Delegate",
  "registration_token": null
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": 1,
      "full_name": "John Doe",
      "email": "user@example.com",
      "tier": "Delegate"
    },
    "message": "Registration successful. Please proceed to payment."
  }
}
```

#### 3. **QR Login** - `POST /api/v1/auth/qr-login`
**Request:**
```json
{
  "qr_code": "DN2025-123456"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "full_name": "John Doe",
      "email": "user@example.com",
      "tier": "VIP"
    }
  }
}
```

#### 4. **Forgot Password** - `POST /api/v1/auth/forgot-password`
**Request:**
```json
{
  "email": "user@example.com"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Password reset link sent to your email"
}
```

#### 5. **Validate Token** - `POST /api/v1/auth/validate-token`
**Request:**
```json
{
  "token": "TOKEN123"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "valid": true,
    "tier": "VIP"
  }
}
```

### User Endpoints (Requires Authentication)

#### 1. **Get User Profile** - `GET /api/v1/user/profile`
**Headers:**
```
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "full_name": "John Doe",
    "email": "user@example.com",
    "tier": "Delegate",
    "qr_code": "DN2025-123456",
    "created_at": "2025-10-30T10:00:00Z"
  }
}
```

#### 2. **Update Profile** - `PUT /api/v1/user/update`
**Headers:**
```
Authorization: Bearer {token}
```

**Request:**
```json
{
  "full_name": "John Updated Doe",
  "email": "newemail@example.com"
}
```

### Registration Endpoints

#### 1. **Get Tiers** - `GET /api/v1/registration/tiers`
**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "VIP",
      "price": 500000.00,
      "currency": "NGN",
      "benefits": [
        "Front-row seating at all sessions",
        "Exclusive VIP lounge access",
        "Private networking dinner",
        "Premium event materials",
        "Priority speaker meet & greet",
        "VIP certificate of attendance"
      ]
    },
    {
      "id": 2,
      "name": "Delegate",
      "price": 150000.00,
      "currency": "NGN",
      "benefits": [
        "Access to all conference sessions",
        "Networking opportunities",
        "Conference materials",
        "Certificate of attendance",
        "Exhibition hall access"
      ]
    },
    {
      "id": 3,
      "name": "Visitor",
      "price": 10000.00,
      "currency": "NGN",
      "benefits": [
        "Access to selected sessions",
        "Exhibition hall access",
        "Basic conference materials",
        "Certificate of attendance"
      ]
    }
  ]
}
```

#### 2. **Verify Payment** - `POST /api/v1/registration/verify-payment`
**Headers:**
```
Authorization: Bearer {token}
```

**Request:**
```json
{
  "reference": "paystack_reference_123456"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "payment_verified": true,
    "user": {
      "id": 1,
      "tier": "Delegate",
      "qr_code": "DN2025-123456"
    }
  }
}
```

### Event Endpoints

#### 1. **Get Event Info** - `GET /api/v1/event/info`
**Response:**
```json
{
  "success": true,
  "data": {
    "name": "Digital Nigeria International Conference 2025",
    "date": "November 11-13, 2025",
    "location": "BAT International Conference Centre, Abuja",
    "attendees": "10,000+",
    "speakers": "70+",
    "sessions": "30+",
    "workshops": "15+"
  }
}
```

#### 2. **Get Speakers** - `GET /api/v1/event/speakers`
**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Dr. Kashifu Inuwa Abdullahi",
      "title": "Director-General of NITDA",
      "bio": "...",
      "image_url": "https://..."
    }
  ]
}
```

## 🔧 Flutter App Configuration

### 1. Update API Base URL

Edit `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Update to your actual API URL
  static const String baseUrl = 'https://your-api-domain.com/api/v1';
  
  // For local development
  static const String localBaseUrl = 'http://your-local-ip:8000/api/v1';
  
  // Toggle between production and development
  static const bool isProduction = true;
}
```

### 2. Add Required Dependencies

Add to `pubspec.yaml`:

```yaml
dependencies:
  http: ^1.1.0
  flutter_secure_storage: ^9.0.0
  shared_preferences: ^2.2.2
```

### 3. Install Paystack Flutter SDK

```yaml
dependencies:
  flutter_paystack: ^1.0.7
```

Update `lib/config/api_config.dart` with your Paystack keys:

```dart
static const String paystackPublicKey = 'pk_live_YOUR_PUBLIC_KEY';
```

## 🚀 Backend Implementation (Laravel Example)

### 1. Install Laravel
```bash
composer create-project laravel/laravel digital-nigeria-api
cd digital-nigeria-api
```

### 2. Configure Database
Edit `.env`:
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=digital_nigeria
DB_USERNAME=root
DB_PASSWORD=
```

### 3. Create Migrations
```bash
php artisan make:migration create_users_table
php artisan make:migration create_registration_tiers_table
php artisan make:migration create_payments_table
php artisan migrate
```

### 4. Install JWT Authentication
```bash
composer require tymon/jwt-auth
php artisan vendor:publish --provider="Tymon\JWTAuth\Providers\LaravelServiceProvider"
php artisan jwt:secret
```

### 5. Create Controllers
```bash
php artisan make:controller Api/AuthController
php artisan make:controller Api/UserController
php artisan make:controller Api/RegistrationController
```

### 6. Define Routes
Edit `routes/api.php`:
```php
Route::prefix('v1')->group(function () {
    // Public routes
    Route::post('/auth/login', [AuthController::class, 'login']);
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/qr-login', [AuthController::class, 'qrLogin']);
    Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword']);
    Route::post('/auth/validate-token', [AuthController::class, 'validateToken']);
    
    Route::get('/registration/tiers', [RegistrationController::class, 'getTiers']);
    Route::get('/event/info', [EventController::class, 'getInfo']);
    
    // Protected routes
    Route::middleware('auth:api')->group(function () {
        Route::get('/user/profile', [UserController::class, 'profile']);
        Route::put('/user/update', [UserController::class, 'update']);
        Route::post('/registration/verify-payment', [RegistrationController::class, 'verifyPayment']);
    });
});
```

## 🔐 Security Best Practices

1. **Use HTTPS** in production
2. **Validate all inputs** on the backend
3. **Use JWT tokens** with expiration
4. **Hash passwords** with bcrypt
5. **Rate limit** API endpoints
6. **Enable CORS** properly
7. **Sanitize user inputs**
8. **Use environment variables** for sensitive data

## 📱 Testing the Integration

### 1. Test Login
```bash
curl -X POST https://your-api.com/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

### 2. Test with Postman
Import this collection and test all endpoints.

### 3. Test in Flutter App
Run the app and check debug console for API responses.

## 🐛 Troubleshooting

### Common Issues:

1. **CORS errors**: Configure CORS in backend
2. **Connection refused**: Check API URL and firewall
3. **401 Unauthorized**: Verify token is being sent
4. **Timeout errors**: Increase timeout duration
5. **SSL errors**: Ensure valid SSL certificate

## 📞 Support

For API integration support:
- Email: support@digitalnigeria.gov.ng
- Documentation: https://api.digitalnigeria.gov.ng/docs

---

**Last Updated:** October 30, 2025
**Version:** 1.0.0
