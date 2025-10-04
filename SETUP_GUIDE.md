# AI Quiz App - Setup Guide

Complete setup instructions for the Flutter AI Quiz Application.

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Flutter SDK** (3.0+)
   ```bash
   flutter --version
   ```

2. **Dart SDK** (2.17+)
   ```bash
   dart --version
   ```

3. **Android Studio** or **Xcode** (for mobile development)

4. **Git**

## Step 1: Clone and Install Dependencies

```bash
# Navigate to project directory
cd /workspace

# Install Flutter dependencies
flutter pub get

# Check for any issues
flutter doctor
```

## Step 2: Firebase Setup

### 2.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select existing project
3. Enter project name (e.g., "ai-quiz-app")
4. Follow the setup wizard

### 2.2 Enable Firebase Services

In your Firebase project:

1. **Authentication**
   - Go to Authentication → Sign-in method
   - Enable "Email/Password" provider
   - Click "Save"

2. **Cloud Firestore**
   - Go to Firestore Database
   - Click "Create database"
   - Choose "Start in test mode" (for development)
   - Select a region
   - Click "Enable"

### 2.3 Configure Firebase for Flutter

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Add to PATH if needed
export PATH="$PATH":"$HOME/.pub-cache/bin"

# Configure Firebase
flutterfire configure
```

Follow the prompts:
- Select your Firebase project
- Select platforms (Android, iOS, Web)
- This will generate `firebase_options.dart` automatically

### 2.4 Set Up Firestore Security Rules

In Firebase Console → Firestore Database → Rules, add:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Quiz results collection
    match /quiz_results/{resultId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }
    
    // Cached quizzes collection
    match /cached_quizzes/{quizId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow write: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
  }
}
```

Click "Publish"

## Step 3: Google Gemini API Setup

### 3.1 Get API Key

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy the generated API key

### 3.2 Configure API Key

Create a `.env` file in the project root:

```bash
cp .env.example .env
```

Edit `.env` and add your API key:

```
GEMINI_API_KEY=your_actual_api_key_here
```

**Important:** Never commit the `.env` file to version control!

### 3.3 Update Code with API Key

Open `lib/providers/quiz_provider.dart` and update line 14:

```dart
final geminiServiceProvider = Provider<GeminiService>((ref) {
  // Load from environment or secure storage
  const apiKey = String.fromEnvironment('GEMINI_API_KEY', 
      defaultValue: 'YOUR_API_KEY_HERE');
  return GeminiService(apiKey: apiKey);
});
```

Replace `'YOUR_API_KEY_HERE'` with your actual API key, or run with:

```bash
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

## Step 4: Android Configuration

### 4.1 Update Package Name (Optional)

If you want to change the package name from `com.example.ai_quiz_app`:

1. Update `android/app/build.gradle`:
   ```gradle
   defaultConfig {
       applicationId "com.yourcompany.ai_quiz_app"
       // ...
   }
   ```

2. Update `android/app/src/main/AndroidManifest.xml`

3. Rename package directories and update Kotlin files

### 4.2 Add Google Services

The `google-services.json` file should be automatically added by FlutterFire CLI.

Verify it exists at: `android/app/google-services.json`

### 4.3 Update build.gradle

Ensure `android/app/build.gradle` has:

```gradle
apply plugin: 'com.google.gms.google-services'
```

## Step 5: iOS Configuration (if targeting iOS)

### 5.1 Install Pods

```bash
cd ios
pod install
cd ..
```

### 5.2 Configure GoogleService-Info.plist

The `GoogleService-Info.plist` file should be automatically added by FlutterFire CLI.

Verify it's in Xcode under Runner target.

## Step 6: Font Setup (Optional)

The app uses Poppins font. To add it:

1. Download Poppins font from [Google Fonts](https://fonts.google.com/specimen/Poppins)

2. Create fonts directory:
   ```bash
   mkdir -p assets/fonts
   ```

3. Add font files:
   - `assets/fonts/Poppins-Regular.ttf`
   - `assets/fonts/Poppins-Medium.ttf`
   - `assets/fonts/Poppins-SemiBold.ttf`
   - `assets/fonts/Poppins-Bold.ttf`

The fonts are already configured in `pubspec.yaml`.

## Step 7: Run the App

### Development Mode

```bash
# Run on connected device
flutter run

# Run with API key
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here

# Run in debug mode with hot reload
flutter run -d chrome  # For web
flutter run -d android # For Android
flutter run -d ios     # For iOS
```

### Build for Production

```bash
# Android APK
flutter build apk --release --dart-define=GEMINI_API_KEY=your_api_key_here

# Android App Bundle (for Google Play)
flutter build appbundle --release --dart-define=GEMINI_API_KEY=your_api_key_here

# iOS
flutter build ios --release --dart-define=GEMINI_API_KEY=your_api_key_here
```

## Step 8: Testing

### Test Firebase Connection

1. Run the app
2. Try to sign up with a new account
3. Check Firebase Console → Authentication to see if user was created
4. Check Firestore to see if user document was created

### Test Gemini API

1. Log in to the app
2. Select a quiz category
3. Try to generate a quiz
4. If successful, you should see AI-generated questions

## Troubleshooting

### Common Issues

1. **Firebase not initialized**
   ```
   Solution: Make sure you ran 'flutterfire configure'
   ```

2. **Gemini API key invalid**
   ```
   Solution: Double-check your API key in .env or --dart-define
   ```

3. **Build errors**
   ```bash
   # Clean and rebuild
   flutter clean
   flutter pub get
   flutter run
   ```

4. **Firestore permission denied**
   ```
   Solution: Check your Firestore security rules
   ```

5. **Hot reload not working**
   ```bash
   # Stop app and run again
   flutter run
   ```

### Getting Help

- Check Flutter documentation: https://docs.flutter.dev/
- Firebase documentation: https://firebase.google.com/docs/flutter/setup
- Gemini API documentation: https://ai.google.dev/docs

## Security Best Practices

1. **Never commit API keys** to version control
2. **Use environment variables** for sensitive data
3. **Update Firestore security rules** for production
4. **Enable Firebase App Check** for production
5. **Implement rate limiting** for Gemini API calls
6. **Use ProGuard/R8** for Android release builds

## Next Steps

1. Customize the app theme in `lib/providers/theme_provider.dart`
2. Add more quiz categories in `lib/models/quiz_category.dart`
3. Implement achievement system
4. Add social sharing features
5. Implement analytics
6. Add app icon and splash screen
7. Set up CI/CD pipeline
8. Prepare for app store submission

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please create an issue on the GitHub repository.
