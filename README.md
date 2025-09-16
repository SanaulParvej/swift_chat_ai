# SwiftChat AI

A modern Flutter chat application powered by Groq API with beautiful Material 3 design.

## Features

- 💬 Real-time AI chat with Groq API
- 🔍 Message search functionality  
- 📊 Chat statistics and insights
- 🎨 Dark/light theme support
- 💾 Local message persistence with Hive
- 🎯 Conversation starters
- 📱 Material 3 design system

## Setup Instructions

### 1. Clone the repository
```bash
git clone <your-repo-url>
cd swift_chat_ai
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Environment Setup
1. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` file and add your Groq API key:
   ```
   GROQ_API_KEY=your_actual_groq_api_key_here
   GROQ_MODEL=llama-3.1-8b-instant
   GROQ_BASE_URL=https://api.groq.com/openai/v1/chat/completions
   ```

### 4. Get your Groq API Key
1. Visit [Groq Console](https://console.groq.com/)
2. Create an account or sign in
3. Generate an API key
4. Copy the key to your `.env` file

### 5. Run the app
```bash
flutter run
```

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Project Structure

```
lib/
├── controllers/     # GetX controllers for state management
├── models/         # Data models
├── screens/        # UI screens
├── services/       # API and storage services
├── utils/          # Utilities and themes
├── widgets/        # Reusable widgets
└── main.dart       # App entry point
```

## Technologies Used

- **Flutter SDK** - Cross-platform mobile framework
- **GetX** - State management and routing
- **Hive** - Local database for message storage
- **HTTP** - API communication
- **Material 3** - Modern UI design system
- **Groq API** - AI chat responses

## Important Notes

- Never commit your `.env` file to Git
- The `.env.example` file shows the required environment variables
- Make sure to add your actual Groq API key before running the app

## License

This project is licensed under the MIT License.