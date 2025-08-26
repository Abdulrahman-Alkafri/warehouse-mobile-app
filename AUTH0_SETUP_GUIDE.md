# 🚀 Auth0 Setup Guide for Warehouse Management Flutter App

## 📱 Auth0 Configuration

Your Auth0 domain is already configured: `dev-sbu2qwqfd8j0zwlm.us.auth0.com`

### 🔧 Required Settings in Auth0 Dashboard

1. **Go to your Auth0 Application Settings**
2. **Add these Allowed Callback URLs:**
   ```
   com.example.hello_world://callback
   ```

3. **Add these Allowed Logout URLs:**
   ```
   com.example.hello_world://callback
   ```

4. **Application Type:** Native (Mobile/Desktop)

5. **Advanced Settings > Grant Types:**
   - ✅ Authorization Code
   - ✅ Refresh Token

### 🎯 Platform-Specific URLs

#### 🤖 Android
- **Development:** `com.example.hello_world://callback`
- **Production:** `com.example.hello_world://callback`

#### 🍎 iOS  
- **Development:** `com.example.hello_world://callback`
- **Production:** `com.example.hello_world://callback`

#### 🌐 Web (Flutter Web)
- **Development:** `http://localhost:*` (Flutter uses random ports)
- **Production:** `https://yourdomain.com/callback`

### 🏗️ How Android Deep Links Work

1. **User taps "Sign In"** → Opens Auth0 Universal Login in browser
2. **User authenticates** → Auth0 redirects to: `com.example.hello_world://callback?code=...`
3. **Android Intent Filter** catches the URL and opens your app
4. **Auth0 Flutter SDK** automatically processes the tokens
5. **User is logged in** ✅

The Android manifest is already configured with the intent filter:
```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="com.example.hello_world" />
</intent-filter>
```

## 🎨 App Features

### ✨ **Spectacular UI Elements:**
- **Gradient backgrounds** with glassmorphism effects
- **Smooth animations** using flutter_animate
- **Dark/Light mode** toggle
- **Role-based dashboards** (PICKER/STORER)
- **Beautiful cards** with hover effects
- **Loading animations** and shimmer effects

### 👤 **Role-Based Functionality:**
- **PICKER Role:**
  - "My Orders" tab - Shows assigned orders
  - "All Orders" tab - Shows all available orders
  - Order details with item locations
  
- **STORER Role:**
  - "My Shipments" tab - Shows assigned shipments
  - "All Shipments" tab - Shows all shipments
  - Shipment details with storage locations

### 🔐 **Auth0 Integration:**
- Uses Auth0's **Universal Login** (no custom login screen)
- **Automatic token management**
- **Role extraction** from Auth0 custom claims
- **Secure logout** and session management

## 🏃‍♂️ Running the App

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Update .env file with your Auth0 credentials:**
   ```
   AUTH0_DOMAIN=dev-sbu2qwqfd8j0zwlm.us.auth0.com
   AUTH0_CLIENT_ID=your_client_id_here
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

## 🎭 Mock Data

The app includes realistic mock data for development:
- **Orders** with different statuses (Pending, Picking, Completed)
- **Shipments** with various states (In Transit, Arrived, Storing)
- **Priority levels** and **location assignments**
- **Progress tracking** for items

## 🔄 API Integration

Replace mock data in these providers with real API calls:
- `lib/providers/orders_provider.dart`
- `lib/providers/shipments_provider.dart`

The API service is already configured with:
- **Dio HTTP client**
- **Bearer token authentication**
- **Error handling**
- **Base URL from .env**

## 🎨 UI Highlights

This app showcases:
- **Modern Material 3** design system
- **Spectacular animations** and transitions  
- **Responsive layouts** for all screen sizes
- **Professional color schemes** and typography
- **Intuitive navigation** and user experience

Perfect for a warehouse management mobile app! 🚀✨