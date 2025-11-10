# Quick Testing Guide - Digital Nigeria 2025

## Prerequisites
✅ Backend server running on: `http://127.0.0.1:8000`
✅ Database: `dig_nig_db` connected
✅ Flutter app running in web/mobile

---

## Test Scenarios

### ✅ Successful Registration (New User)

**Steps:**
1. Fill in registration form:
   - Full Name: Test User
   - Email: testuser123@example.com *(use a new email)*
   - Password: Password123
   - Tier: Select any (VIP/Delegate/Visitor)
   - Token: Leave empty (optional)

2. Click "PAY SECURELY WITH PAYSTACK"

**Expected Result:**
- Loading indicator appears
- User created in database
- Payment initialization succeeds
- Dialog shows "Complete Payment" with Paystack URL
- No errors

---

### ❌ Registration Error: Duplicate Email

**Steps:**
1. Try registering with email: `nzubechukwu00176@gmail.com` *(already exists)*

**Expected Result:**
- Error dialog appears
- Shows: "The email has already been taken."
- Red error icon
- "OK" button to dismiss

---

### ❌ Registration Error: Validation Failure

**Steps:**
1. Leave fields empty or enter invalid data
2. Click register

**Expected Result:**
- Error dialog appears
- Shows validation errors (e.g., "The email field is required")
- Clear error message

---

### ✅ Successful Login

**Steps:**
1. Go to login screen
2. Enter credentials:
   - Email: nzubechukwu00176@gmail.com
   - Password: *(your password)*

3. Click "LOGIN"

**Expected Result:**
- Loading indicator appears
- Success message: "Welcome to Digital Nigeria 2025!"
- Navigate to HomeScreen
- Token saved

---

### ❌ Login Error: Invalid Email

**Steps:**
1. Enter email: nonexistent@example.com
2. Enter any password
3. Click "LOGIN"

**Expected Result:**
- Red SnackBar appears
- Shows: "No account found with this email address"

---

### ❌ Login Error: Wrong Password

**Steps:**
1. Enter existing email: nzubechukwu00176@gmail.com
2. Enter wrong password: wrongpassword123
3. Click "LOGIN"

**Expected Result:**
- Red SnackBar appears
- Shows: "Invalid password"

---

### ❌ Login Error: Pending Account

**Steps:**
1. Register a new user but don't complete payment
2. Try to login with that email

**Expected Result:**
- Red SnackBar appears
- Shows: "Your account is pending payment verification. Please complete your payment first."

---

## How to Check Backend Logs

### View All Recent Logs
```powershell
Get-Content "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" -Tail 50
```

### View Registration Logs Only
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"Registration"
```

### View Login Logs Only
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"Login"
```

### View Payment Logs Only
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"Payment"
```

### View Errors Only
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"ERROR"
```

---

## Database Queries

### View All Users
```bash
php artisan tinker --execute="App\Models\User::all(['id', 'email', 'full_name', 'tier', 'status'])->toArray()"
```

### View Specific User
```bash
php artisan tinker --execute="App\Models\User::where('email', 'YOUR_EMAIL')->first()"
```

### Delete Test User
```bash
php artisan tinker --execute="App\Models\User::where('email', 'testuser123@example.com')->delete(); echo 'User deleted';"
```

### View All Payments
```bash
php artisan tinker --execute="App\Models\Payment::with('user')->get(['id', 'user_id', 'reference', 'amount', 'status'])->toArray()"
```

---

## Expected Server Logs

### Successful Registration
```
[INFO] Registration attempt: email=test@example.com, tier=Visitor
[INFO] Registration successful: user_id=4
[INFO] Payment initialization attempt: email=test@example.com
[INFO] Payment initialized successfully: user_id=4, reference=DN2025_xxx
```

### Failed Registration (Duplicate Email)
```
[INFO] Registration attempt: email=duplicate@example.com
[ERROR] Registration validation failed: {"email":["The email has already been taken."]}
```

### Successful Login
```
[INFO] Login attempt: email=user@example.com
[INFO] Login successful: user_id=2
```

### Failed Login (Wrong Password)
```
[INFO] Login attempt: email=user@example.com
[WARNING] Login failed - invalid password: email=user@example.com
```

---

## Known Issues (Expected - Not Errors)

### ⚠️ OneSignal Web Warning
```
⚠️ OneSignal: Web platform has limited support. Skipping initialization.
```
**Why:** OneSignal doesn't fully support web platform
**Impact:** None - notifications work on mobile
**Action:** No action needed

### ⚠️ CORS Logo Error
```
Access to XMLHttpRequest at 'https://digitalnigeria.gov.ng/...' blocked by CORS
```
**Why:** External site doesn't allow cross-origin requests
**Impact:** None - placeholder image is shown
**Action:** No action needed

---

## Troubleshooting

### Issue: 422 Error on Registration
**Check:**
1. Are all required fields filled?
2. Is the email already registered? (Check database)
3. Is the tier valid? (VIP/Delegate/Visitor)

**View Error:**
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"validation failed"
```

### Issue: 500 Error on Login
**Check:**
1. Is the backend server running?
2. Check Laravel logs for exception details

**View Error:**
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"Login exception"
```

### Issue: Payment Initialization Fails
**Check:**
1. Is Paystack configuration correct in `.env`?
2. Is the tier valid and not full?
3. Check payment logs

**View Error:**
```powershell
type "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\storage\logs\laravel.log" | findstr /C:"Payment initialization"
```

---

## Emergency Commands

### Restart Laravel Server
```bash
# Kill current server (Ctrl+C in terminal)
# Then start again:
php "C:\Users\Chu Tianfan\Documents\digitalNigeria\backend\artisan" serve --host=127.0.0.1 --port=8000
```

### Clear All Test Data
```bash
# Delete all users except admin
php artisan tinker --execute="App\Models\User::where('id', '>', 1)->delete();"

# Delete all payments
php artisan tinker --execute="App\Models\Payment::truncate();"

# Clear cache
php artisan cache:clear
php artisan config:clear
```

### Reset Database
```bash
php artisan migrate:fresh --seed
```

---

## Success Indicators

✅ **Registration Working:**
- User record created in `users` table
- Payment record created in `payments` table
- Paystack URL returned
- No 422 or 500 errors

✅ **Login Working:**
- Token returned in response
- User navigated to HomeScreen
- No 500 errors
- Appropriate errors for wrong credentials

✅ **Error Handling Working:**
- Clear error messages shown to user
- Errors logged in Laravel logs
- No generic "Error" messages
- User can understand what went wrong

---

## Next Development Steps

1. **Implement Paystack Webview**
   - Install `webview_flutter` or `flutter_inappwebview`
   - Open Paystack URL in webview
   - Handle payment callback

2. **Complete Payment Verification**
   - Webhook handler for Paystack
   - Update user status after payment
   - Generate QR code
   - Send confirmation email

3. **QR Code Login**
   - Test QR code generation
   - Test QR code scanning
   - Test QR code authentication

4. **Token-Based Registration**
   - Test with pre-generated tokens
   - Verify account auto-activation
   - Skip payment flow

---

## Contact Support

If you encounter any issues not covered here:
1. Check Laravel logs first
2. Check browser console
3. Verify backend is running
4. Check database records

All error messages are now detailed and actionable! 🚀
