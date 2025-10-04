# AI Quiz App

A Flutter educational quiz application powered by Google Gemini AI for dynamic question generation.

## Features

- 🔐 **Firebase Authentication** - Secure login/signup with email and password
- 🤖 **AI-Powered Quiz Generation** - Generate custom quizzes using Google Gemini API
- 📊 **Progress Tracking** - Track your learning journey across multiple categories
- 🎯 **Multiple Categories** - Mathematics, Science, History, Geography, and more
- ⏱️ **Timed Quizzes** - Challenge yourself with countdown timers
- 📈 **Detailed Analytics** - View your performance statistics and progress charts
- 🌙 **Dark Mode** - Eye-friendly dark theme support
- 🏆 **Achievements** - Earn badges for completing milestones
- 📱 **Responsive Design** - Works seamlessly on mobile and tablet

## Setup Instructions

### Prerequisites

1. Flutter SDK (3.0+)
2. Dart SDK (2.17+)
3. Firebase account
4. Google Gemini API key

### Configuration

1. **Firebase Setup**
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Configure Firebase
   flutterfire configure
   ```

2. **Google Gemini API**
   - Get your API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Create a `.env` file in the project root:
   ```
   GEMINI_API_KEY=your_api_key_here
   ```

3. **Install Dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the App**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── models/              # Data models
├── services/            # Business logic and API services
├── providers/           # Riverpod state management
├── views/              # UI screens
├── widgets/            # Reusable components
├── utils/              # Utilities and constants
└── main.dart           # App entry point
```

## Architecture

The app follows clean architecture principles with:
- **Models**: Data structures
- **Services**: Firebase, Gemini API, and business logic
- **Providers**: State management using Riverpod
- **Views**: UI screens
- **Widgets**: Reusable UI components

## Technologies Used

- **Flutter** - UI framework
- **Riverpod** - State management
- **Firebase Authentication** - User authentication
- **Cloud Firestore** - Cloud database
- **Google Gemini AI** - Quiz question generation
- **Go Router** - Navigation
- **FL Chart** - Data visualization

## License

This project is licensed under the MIT License.
