# Aevo App - Setup Guide

## Quick Start

Welcome to Aevo! This guide will help you get the app running in minutes.

## Step 1: Install Dependencies

```bash
flutter pub get
```

## Step 2: Firebase Setup

### Option A: Quick Start (Development Mode)

If you want to test the app without full Firebase setup, you can temporarily modify the code. However, **Firebase is required** for authentication.

### Option B: Full Firebase Setup

1. **Create Firebase Project**
   - Go to https://console.firebase.google.com
   - Click "Add project"
   - Follow the wizard to create your project

2. **Add Android App**
   - Click "Add app" → Android
   - Package name: `com.aevo.app` (or check your `android/app/build.gradle`)
   - Download `google-services.json`
   - Place it in `android/app/google-services.json`

3. **Add iOS App** (if targeting iOS)
   - Click "Add app" → iOS
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/GoogleService-Info.plist`

4. **Enable Authentication**
   - Go to Authentication → Sign-in method
   - Enable "Email/Password"

## Step 3: Run the App

```bash
flutter run
```

## Step 4: Test Accounts

For development, create a test account directly in the app:

1. Open the app
2. Tap "Sign Up"
3. Enter:
   - Name: Test User
   - Email: test@example.com
   - Password: 123456
   - Role: Student or Mentor
4. Tap "Create Account"
5. You'll be logged in automatically!

## Project Status

### ✅ Completed
- Firebase Authentication (Login/Signup)
- Dashboard with progress, streaks, and goals
- Task list UI with checkboxes
- Profile screen with user info
- Chat placeholder
- Bottom navigation
- Pastel theme and Nunito font

### 🚧 In Progress
- SQLite database implementation for tasks
- Persistent data storage
- Real-time chat backend
- Notification system

### 📋 To Do
- Backend API integration
- File uploads
- Push notifications
- Offline mode enhancements

## Troubleshooting

### Firebase errors
- Make sure `google-services.json` is in the correct location
- Run `flutter clean` and rebuild
- Check Firebase console for enabled services

### Build errors
- Run `flutter pub get`
- Delete `pubspec.lock` and reinstall
- Check Flutter version (`flutter --version`)

### Login not working
- Verify Firebase Authentication is enabled
- Check internet connection
- Try creating a new account

## Architecture

### State Management
- **Provider** - Used for AuthProvider
- Simple and effective for this app size

### Database
- **SQLite** (pending) - For offline task storage
- **Firebase Auth** - For user authentication

### UI/UX
- Material Design 3
- Pastel color scheme for calm environment
- Nunito font for readability
- Large touch targets for accessibility

## Development Tips

1. **Add new screens**: Create in `lib/screens/main/`
2. **Add providers**: Create in `lib/providers/`
3. **Add models**: Create in `lib/models/`
4. **Add widgets**: Create in `lib/widgets/`

## Need Help?

- Check the code comments - everything is well documented
- Review the Flutter docs: https://docs.flutter.dev
- Firebase docs: https://firebase.google.com/docs

Happy coding! 🚀

