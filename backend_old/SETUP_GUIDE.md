# Digital Nigeria 2025 - Laravel Backend Setup Guide

## 📋 Prerequisites

- PHP 8.1 or higher
- Composer
- MySQL database
- Laravel 10.x

## 🚀 Quick Setup

### Step 1: Install Laravel (if not already installed)

```bash
cd backend
composer install
```

If you don't have a fresh Laravel installation, run:

```bash
composer create-project laravel/laravel backend
cd backend
```

Then copy all the files from the `backend` folder I created into your Laravel project.

### Step 2: Configure Environment

Copy `.env.example` to `.env`:

```bash
copy .env.example .env
```

Update the following in your `.env` file:

```env
# Your MySQL database details
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=digital_nigeria
DB_USERNAME=root
DB_PASSWORD=your_mysql_password

# Paystack Keys (Already set for you)
PAYSTACK_PUBLIC_KEY=pk_test_25fe587756913b0145028b58b5a174db21ce9f18
PAYSTACK_SECRET_KEY=sk_test_43e8b2a8425443186d1d3e8f4a4654f9e4173919
```

### Step 3: Generate Application Key

```bash
php artisan key:generate
```

### Step 4: Install JWT Authentication

```bash
composer require tymon/jwt-auth
```

Then publish the config:

```bash
php artisan vendor:publish --provider="Tymon\JWTAuth\Providers\LaravelServiceProvider"
```

Generate JWT secret:

```bash
php artisan jwt:secret
```

### Step 5: Run Migrations

```bash
php artisan migrate
```

This will create all the necessary database tables:
- users
- registration_tiers
- payments
- password_reset_tokens
- registration_tokens

### Step 6: Seed Database

```bash
php artisan db:seed
```

This will populate:
- **3 Registration Tiers** (VIP: ₦500k, Delegate: ₦150k, Visitor: ₦10k)
- **160 Registration Tokens** (10 VIP, 50 Delegate, 100 Visitor)

### Step 7: Start the Server

```bash
php artisan serve
```

Your API will be available at: `http://127.0.0.1:8000`

### Step 8: Update Flutter App

Update the `baseUrl` in `lib/config/api_config.dart`:

```dart
static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
// Or use your computer's local IP for mobile testing
// static const String baseUrl = 'http://192.168.1.XXX:8000/api/v1';
```

## 🔑 API Endpoints

### Authentication
- `POST /api/v1/auth/login` - Login
- `POST /api/v1/auth/register` - Register
- `POST /api/v1/auth/qr-login` - QR Login
- `POST /api/v1/auth/forgot-password` - Forgot Password
- `POST /api/v1/auth/validate-token` - Validate Registration Token

### Registration & Payment
- `GET /api/v1/registration/tiers` - Get all tiers
- `POST /api/v1/registration/initialize-payment` - Initialize Paystack payment
- `POST /api/v1/registration/verify-payment` - Verify payment

### User (Protected)
- `GET /api/v1/user/profile` - Get user profile
- `POST /api/v1/user/update` - Update profile
- `POST /api/v1/user/logout` - Logout

## 🧪 Testing the API

### 1. Test Registration Tiers
```bash
curl http://127.0.0.1:8000/api/v1/registration/tiers
```

### 2. Test User Registration
```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "full_name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "tier": "Visitor"
  }'
```

### 3. Test Login
```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

### 4. Test with Registration Token

Get a token from database:
```sql
SELECT token, tier FROM registration_tokens WHERE is_active = 1 LIMIT 1;
```

Register with token:
```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "full_name": "Jane Smith",
    "email": "jane@example.com",
    "password": "password123",
    "token": "DN2025-XXXXXXXXXX"
  }'
```

## 📱 Sample Registration Tokens

After seeding, you'll have tokens like:
- **VIP Tokens**: DN2025-XXXXXXXXXX (10 tokens)
- **Delegate Tokens**: DN2025-XXXXXXXXXX (50 tokens)
- **Visitor Tokens**: DN2025-XXXXXXXXXX (100 tokens)

Check your database to get actual tokens:
```sql
SELECT * FROM registration_tokens WHERE is_active = 1;
```

## 🔐 Sample Test Users

After registration, you can test login with:

**Email**: john@example.com  
**Password**: password123

## 💳 Testing Paystack Integration

### Test Cards (Paystack Test Mode)

**Successful Transaction:**
- Card Number: `4084 0840 8408 4081`
- CVV: `408`
- Expiry: `12/26`
- PIN: `0000`

**Failed Transaction:**
- Card Number: `4084 0840 8408 4081`
- CVV: `408`
- Expiry: `12/26`
- PIN: `0000` (decline OTP)

## 🌐 CORS Configuration

CORS is already configured in `app/Http/Middleware/Cors.php` to allow requests from your Flutter app.

## 📊 Database Structure

```
digital_nigeria
├── users (stores all registered users)
├── registration_tiers (VIP, Delegate, Visitor tiers)
├── payments (all payment transactions)
├── password_reset_tokens (password reset requests)
└── registration_tokens (pre-generated access tokens)
```

## 🔧 Troubleshooting

### Issue: Migration fails
**Solution**: Make sure your MySQL database `digital_nigeria` exists:
```sql
CREATE DATABASE digital_nigeria;
```

### Issue: JWT secret not found
**Solution**: Run:
```bash
php artisan jwt:secret
```

### Issue: CORS errors from Flutter
**Solution**: Add this to `bootstrap/app.php`:
```php
->withMiddleware(function (Middleware $middleware) {
    $middleware->api(prepend: [
        \App\Http\Middleware\Cors::class,
    ]);
})
```

### Issue: Paystack payment fails
**Solution**: 
1. Check your Paystack keys in `.env`
2. Make sure you're using test cards
3. Check Paystack dashboard for transaction logs

## 🎯 Next Steps

1. ✅ Backend is ready
2. ✅ Database is configured
3. ✅ Paystack is integrated
4. 🔄 Update Flutter app baseUrl
5. 🔄 Test registration flow
6. 🔄 Test payment flow
7. 🔄 Test QR code login

## 📞 Support

If you encounter issues:
1. Check Laravel logs: `storage/logs/laravel.log`
2. Check database connection: `php artisan migrate:status`
3. Test API endpoints with Postman or curl
4. Verify Paystack keys are correct

## 🚀 Production Deployment

When ready for production:

1. Update `.env`:
   - Set `APP_ENV=production`
   - Set `APP_DEBUG=false`
   - Use production database
   - Use Paystack live keys

2. Optimize Laravel:
   ```bash
   php artisan config:cache
   php artisan route:cache
   php artisan view:cache
   ```

3. Deploy to server (e.g., DigitalOcean, AWS, Heroku)

4. Update Flutter app with production URL

---

**Your backend is now ready! 🎉**

Start the Laravel server with `php artisan serve` and test your Flutter app!
