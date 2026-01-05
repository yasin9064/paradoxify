# 🎵 Paradoxify - Production-Ready Music Streaming App

A beautiful, futuristic music streaming application built with Flutter, featuring full backend integration with Firebase.

![Flutter](https://img.shields.io/badge/Flutter-3.9.2+-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Integrated-FFCA28?logo=firebase)
![Riverpod](https://img.shields.io/badge/State-Riverpod-00A67E)
![License](https://img.shields.io/badge/License-MIT-green)

---

## ✨ Features

### 🎧 Audio Playback

- [x] Full music player with play, pause, seek
- [x] Next/previous track navigation
- [x] Shuffle and repeat modes
- [x] Real-time progress tracking
- [x] Playlist queue management
- [x] Auto-play next song
- [x] Mini player (always visible)
- [x] Full player screen with gestures

### 🔐 Authentication & Backend

- [x] Email/Password authentication
- [x] Google Sign-In
- [x] User profiles
- [x] Real-time data sync
- [x] Secure Firestore database
- [x] Password reset functionality
- [x] Account management

### 📚 Library Management

- [x] Like/Unlike songs
- [x] Create playlists
- [x] Delete playlists
- [x] Real-time playlist sync
- [x] Listening history tracking
- [x] Liked songs collection

### 🔍 Discovery

- [x] Search songs, artists, albums
- [x] Genre browsing
- [x] Trending songs
- [x] Real iTunes API integration
- [x] High-quality album art

### 🎨 Beautiful UI/UX

- [x] Dark-mode first design
- [x] Neon gradient accents
- [x] Smooth animations
- [x] Material 3 design
- [x] Responsive layout
- [x] Glassmorphic effects
- [x] Hero animations
- [x] Custom bottom navigation

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── providers/          # Riverpod state management
│   │   ├── backend_providers.dart
│   │   └── music_providers.dart
│   ├── services/          # Business logic
│   │   ├── auth_service.dart
│   │   ├── database_service.dart
│   │   └── music_service.dart
│   ├── router/            # Navigation
│   │   └── app_router.dart
│   ├── theme/             # Design system
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   └── widgets/           # Shared components
│       └── scaffold_with_navbar.dart
│
├── features/
│   ├── auth/              # Authentication
│   │   └── presentation/
│   │       └── login_screen.dart
│   ├── home/              # Home feed
│   │   └── presentation/
│   │       └── home_screen.dart
│   ├── search/            # Search & discovery
│   │   └── presentation/
│   │       └── search_screen.dart
│   ├── library/           # User library
│   │   └── presentation/
│   │       └── library_screen.dart
│   ├── player/            # Music player
│   │   ├── domain/        # Models
│   │   ├── providers/     # Player state
│   │   └── presentation/  # UI
│   ├── splash/            # Splash screen
│   └── onboarding/        # Onboarding flow
│
├── firebase_options.dart  # Firebase config
├── main.dart             # App entry point
└── app.dart              # Root widget
```

**Design Pattern**: Clean Architecture + Feature-First  
**State Management**: Riverpod  
**Navigation**: GoRouter with StatefulShellRoute  
**Backend**: Firebase (Auth + Firestore)

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.9.2 or higher
- Dart SDK 3.0.0 or higher
- Firebase CLI
- Android Studio / Xcode (for mobile dev)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/yourusername/paradoxify.git
   cd paradoxify
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Configure Firebase** (Required for full functionality)

   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli

   # Login to Firebase
   firebase login

   # Configure your Firebase project
   flutterfire configure
   ```

   This will generate `lib/firebase_options.dart` with your credentials.

4. **Enable Firebase services**

   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Enable **Authentication** (Email/Password & Google)
   - Enable **Firestore Database**
   - Add security rules (see [FIREBASE_SETUP.md](./FIREBASE_SETUP.md))

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 📖 Documentation

- **[IMPLEMENTATION_STATUS.md](./IMPLEMENTATION_STATUS.md)** - Complete feature checklist
- **[FIREBASE_SETUP.md](./FIREBASE_SETUP.md)** - Detailed Firebase setup guide
- **[BACKEND_IMPLEMENTATION.md](./BACKEND_IMPLEMENTATION.md)** - Backend architecture docs

---

## 🎯 Quick Start (Without Firebase)

Want to test the app without setting up Firebase?

1. Install dependencies: `flutter pub get`
2. Run the app: `flutter run`
3. On the login screen, click **"Skip for now"**
4. Enjoy the app with mock data (authentication features won't work)

---

## 🔧 Configuration

### Firebase (Recommended)

The app uses Firebase for backend services:

- **Authentication**: User sign-up/sign-in
- **Firestore**: Database for playlists, likes, history
- **Real-time Sync**: Data syncs across devices

See [FIREBASE_SETUP.md](./FIREBASE_SETUP.md) for complete setup instructions.

### Without Firebase (Limited functionality)

The app can run without Firebase but with limited features:

- ✅ Audio playback works
- ✅ Search works (iTunes API)
- ❌ User accounts disabled
- ❌ Data persistence disabled
- ❌ Playlists won't save

---

## 📦 Dependencies

### Core

- `flutter_riverpod` - State management
- `go_router` - Navigation
- `google_fonts` - Typography

### Audio

- `just_audio` - Audio playback
- `audio_service` - Background playback
- `rxdart` - Reactive programming

### Firebase

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `google_sign_in` - Google OAuth

### UI

- `flutter_animate` - Animations
- `cached_network_image` - Image caching
- `lucide_icons` - Beautiful icons

---

## 🎨 Design System

### Colors

- **Background**: Deep dark blue-black (`#0F0F1A`)
- **Primary**: Electric Violet (`#7F00FF`)
- **Secondary**: Cyan Neon (`#00FFFF`)
- **Accent**: Hot Pink (`#FF007F`)

### Typography

- **Font**: Outfit (Google Fonts)
- **Headings**: Bold, letter-spaced
- **Body**: Regular, comfortable leading

### Components

- Custom bottom navigation
- Glassmorphic cards
- Gradient backgrounds
- Neon accent highlights
- Smooth micro-animations

---

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage
```

---

## 📱 Supported Platforms

- [x] Android (API 21+)
- [x] iOS (12.0+)
- [ ] Web (in progress)
- [ ] Desktop (planned)

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- **iTunes Search API** for free music metadata
- **Firebase** for backend infrastructure
- **Flutter team** for the amazing framework
- **Riverpod** for elegant state management

---

## 📧 Contact

- **Email**: your.email@example.com
- **Twitter**: [@yourusername](https://twitter.com/yourusername)
- **Website**: [paradoxify.app](https://paradoxify.app)

---

## 🗺️ Roadmap

### v1.1 (Next Release)

- [ ] Background playback with audio_service
- [ ] Crossfade between tracks
- [ ] Artist profile pages
- [ ] Album detail pages

### v1.2

- [ ] Synced lyrics
- [ ] Podcast support
- [ ] Social features (share, follow)
- [ ] Offline downloads

### v2.0

- [ ] AI-powered recommendations
- [ ] Live radio
- [ ] Desktop apps
- [ ] Web version

---

**Made with ❤️ using Flutter**

⭐ Star this repo if you found it helpful!
