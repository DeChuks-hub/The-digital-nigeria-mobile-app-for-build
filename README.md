# 🇳🇬 Digital Nigeria 2025 - Event Registration App

A complete event management system with Flutter frontend and Laravel backend, featuring multi-tier registration, Paystack payment integration, and QR code authentication.

## 🎯 Project Overview

This is the official registration and event management app for **Digital Nigeria 2025** (November 11-13, 2025, BAT Centre, Abuja).

### Key Features
- ✅ **Multi-Step Registration** - Seamless 3-step registration process
- ✅ **Tiered Access** - VIP (₦500k), Delegate (₦150k), Visitor (₦10k)
- ✅ **Paystack Payment** - Secure online payment processing (Test keys configured)
- ✅ **QR Code Login** - Quick badge-based authentication
- ✅ **Token Registration** - Pre-authorized access tokens
- ✅ **JWT Authentication** - Secure API authentication
- ✅ **Responsive Design** - Works on mobile, tablet, and desktop
- ✅ **Real-time Database** - MySQL with Laravel ORM

---

## 🚀 **QUICK START - Get Running in 5 Minutes!**

### ⚡ Fast Setup

**1. Backend Setup:**
```bash
cd backend
composer install
copy .env.example .env
# Edit .env: Set DB_DATABASE=digital_nigeria, DB_PASSWORD=your_password
php artisan key:generate
php artisan jwt:secret
php artisan migrate
php artisan db:seed
php artisan serve
```

**2. Flutter Setup:**
```bash
flutter pub get
flutter run -d chrome
```

**3. Done!** The app is now connected to your local database! 🎉

👉 **Full guide:** [QUICK_START.md](QUICK_START.md)

---

## 💳 Paystack Test Credentials (Pre-Configured)

```
Public Key: pk_test_25fe587756913b0145028b58b5a174db21ce9f18
Secret Key: sk_test_43e8b2a8425443186d1d3e8f4a4654f9e4173919

Test Card: 4084 0840 8408 4081
CVV: 408, Expiry: 12/26, PIN: 0000
```

---

## 🗄️ Database Information

**Database Name:** `digital_nigeria`

**Tables Created:**
- `users` - Registered users with QR codes
- `registration_tiers` - VIP, Delegate, Visitor pricing
- `payments` - Paystack transaction records
- `password_reset_tokens` - Password recovery
- `registration_tokens` - Pre-authorized tokens (160 seeded)

**After seeding, you get:**
- 3 Registration tiers with pricing
- 160 Registration tokens (10 VIP, 50 Delegate, 100 Visitor)

---

## 🎯 What Works Right Now

✅ **Login** - Email/password authentication  
✅ **Registration** - 3-step process with tier selection  
✅ **Payment** - Paystack integration (test mode)  
✅ **QR Login** - Badge-based quick access  
✅ **Token Registration** - Skip payment with valid tokens  
✅ **Forgot Password** - Email-based recovery  
✅ **Profile Management** - Update user details  

---

## 🧪 Test the App

### 1. Register New User
- Open app → "Create Account"
- Fill details, select "Visitor" tier
- Use test card for payment
- ✅ Account created, auto-login

### 2. Login with Email
- Use registered email/password
- ✅ JWT token generated

### 3. QR Login
- Get QR from database: `SELECT qr_code FROM users LIMIT 1;`
- Click QR scanner, enter code
- ✅ Quick login

### 4. Token Registration
- Get token: `SELECT token FROM registration_tokens WHERE is_active=1 LIMIT 1;`
- Register with token
- ✅ Skip payment, instant activation

---

## 🔌 API Endpoints

**Base:** `http://127.0.0.1:8000/api/v1`

```
POST /auth/login              # Login
POST /auth/register           # Register
POST /auth/qr-login           # QR login
POST /auth/forgot-password    # Reset password
GET  /registration/tiers      # Get tier pricing
POST /registration/verify-payment  # Verify Paystack
GET  /user/profile           # User details (auth required)
```

---

## 📊 Registration Tiers

| Tier | Price | Capacity | Key Benefits |
|------|-------|----------|--------------|
| VIP | ₦500,000 | 100 | VIP lounge, Speaker dinners, Premium seating |
| Delegate | ₦150,000 | 500 | All sessions, Networking, Materials |
| Visitor | ₦10,000 | 2,000 | Exhibition, Select sessions |

---

## 🛠️ Tech Stack

- **Frontend:** Flutter 3.x, Dart 3.5+
- **Backend:** Laravel 10.x, PHP 8.1+
- **Database:** MySQL
- **Auth:** JWT (tymon/jwt-auth)
- **Payment:** Paystack API
- **Storage:** SharedPreferences (tokens)

---

## 🐛 Troubleshooting

**"Connection refused"**  
→ Start Laravel: `php artisan serve`

**"Database not found"**  
→ Create DB: `CREATE DATABASE digital_nigeria;`

**"JWT secret missing"**  
→ Run: `php artisan jwt:secret`

**Paystack fails**  
→ Use test card: 4084 0840 8408 4081

---

## 🎉 Event Details

**Digital Nigeria 2025**
- 📅 November 11-13, 2025
- 📍 BAT Centre, Abuja
- 👥 10,000+ attendees expected
- 🎤 70+ speakers
- 🌐 https://digitalnigeria.gov.ng

---

**Built with ❤️ for Digital Nigeria 2025 🇳🇬**

