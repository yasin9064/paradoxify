# Firebase Backend Setup Guide for Paradoxify

## 🚀 Quick Start

The backend infrastructure is now fully implemented with Firebase. Follow these steps to connect your own Firebase project.

### Prerequisites

- Flutter SDK installed
- Firebase CLI installed (`npm install -g firebase-tools`)
- Google account for Firebase Console

## 📋 Step-by-Step Setup

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `paradoxify` (or your choice)
4. Enable Google Analytics (recommended)
5. Create project

### 2. Add Android App

1. In Firebase Console, click "Add app" → Android
2. Register app with package name: `com.paradoxify.app`
3. Download `google-services.json`
4. Place it in: `android/app/google-services.json`
5. Follow the setup instructions to modify:
   - `android/build.gradle`
   - `android/app/build.gradle`

### 3. Add iOS App (Optional)

1. In Firebase Console, click "Add app" → iOS
2. Register app with bundle ID: `com.paradoxify.app`
3. Download `GoogleService-Info.plist`
4. Place it in: `ios/Runner/GoogleService-Info.plist`

### 4. Configure Firebase

Run the FlutterFire CLI to automatically configure Firebase:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure Firebase for your Flutter app
flutterfire configure
```

This will:

- Detect your Firebase projects
- Let you select which project to use
- Generate `lib/firebase_options.dart` with real credentials
- Configure all platforms automatically

### 5. Enable Firebase Services

In Firebase Console, enable these services:

#### Authentication

1. Go to **Authentication** → Get Started
2. Enable **Email/Password**

   - Click "Email/Password"
   - Toggle "Enable"
   - Save

3. Enable **Google Sign-In**
   - Click "Google"
   - Toggle "Enable"
   - Enter support email
   - Save

#### Firestore Database

1. Go to **Firestore Database** → Create Database
2. Start in **Test Mode** (for development)
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /{document=**} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```
3. Choose a location (closest to your users)
4. Click "Enable"

#### Firebase Storage (Optional - for user profile pictures)

1. Go to **Storage** → Get Started
2. Start in **Test Mode**
3. Choose same location as Firestore
4. Click "Done"

### 6. Update Firebase Security Rules

#### Firestore Security Rules

Replace the default rules with production-ready ones:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;

      // User's liked songs
      match /likedSongs/{songId} {
        allow read, write: if request.auth.uid == userId;
      }

      // User's playlists
      match /playlists/{playlistId} {
        allow read, write: if request.auth.uid == userId;

        // Playlist songs
        match /songs/{songId} {
          allow read, write: if request.auth.uid == userId;
        }
      }

      // User's history
      match /history/{historyId} {
        allow read, write: if request.auth.uid == userId;
      }
    }
  }
}
```

#### Storage Security Rules (if using)

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
  }
}
```

## 🔧 Configuration Files

### Android Configuration

**android/build.gradle**

```gradle
buildscript {
    dependencies {
        // Add this line
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

**android/app/build.gradle**

```gradle
plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
    // Add this line
    id "com.google.gms.google-services"
}

android {
    defaultConfig {
        minSdkVersion 21  // Firebase requires minimum SDK 21
    }
}
```

### iOS Configuration

**ios/Podfile**

```ruby
platform :ios, '12.0'  # Firebase requires iOS 12+
```

## 🎯 Features Implemented

### ✅ Authentication

- [x] Email/Password sign-up and sign-in
- [x] Google Sign-In
- [x] Password reset
- [x] User profile management
- [x] Sign out
- [x] Account deletion

### ✅ Database (Firestore)

- [x] User profiles
- [x] Liked songs (real-time sync)
- [x] Playlists (create, read, update, delete)
- [x] Playlist songs (add, remove)
- [x] Listening history
- [x] Real-time updates via Streams

### ✅ State Management (Riverpod)

- [x] Auth state provider
- [x] Current user provider
- [x] Liked songs provider
- [x] Playlists provider
- [x] Loading and error states

## 📱 Testing the Backend

### 1. Test Authentication

```dart
// The LoginScreen now has functional authentication
// Try signing up with test@example.com
```

### 2. Test Firestore

```dart
// Like a song
final database = ref.read(databaseServiceProvider);
await database.likeSong(song);

// Create playlist
await database.createPlaylist(name: 'My Playlist');

// Add song to playlist
await database.addSongToPlaylist(playlistId, song);
```

### 3. Monitor Data in Firebase Console

1. Go to **Authentication** → Users (see registered users)
2. Go to **Firestore Database** → Data (see all collections)
3. Watch real-time updates as you interact with the app

## 🔐 Security Best Practices

1. **Never commit Firebase config files with real credentials to public repos**
   Add to `.gitignore`:

   ```
   # Firebase
   google-services.json
   GoogleService-Info.plist
   firebase_options.dart
   ```

2. **Use Environment Variables for sensitive data**

3. **Enable App Check** (prevents unauthorized access):

   - Go to Firebase Console → App Check
   - Register your app
   - Follow setup instructions

4. **Set up Firebase Security Rules** properly (see above)

5. **Enable 2FA** on your Firebase account

## 🚦 Current Status

| Service        | Status         | Notes                      |
| -------------- | -------------- | -------------------------- |
| Firebase Core  | ✅ Configured  | Placeholder credentials    |
| Authentication | ✅ Implemented | Email & Google             |
| Firestore      | ✅ Implemented | Full CRUD operations       |
| Storage        | ⚠️ Optional    | Not required for MVP       |
| Analytics      | ⚠️ Optional    | Can be enabled             |
| Crashlytics    | ⚠️ Optional    | Recommended for production |

## 📝 Next Steps

1. **Run `flutterfire configure`** to replace placeholder credentials
2. **Enable Authentication and Firestore** in Firebase Console
3. **Test sign-up flow** in the app
4. **Verify data is saving** in Firestore Console
5. **Update security rules** before going to production

## 🆘 Troubleshooting

### "Firebase not initialized" error

- Make sure `Firebase.initializeApp()` is called in `main.dart`
- Check that `firebase_options.dart` has real credentials

### "Permission denied" in Firestore

- Check Firestore Security Rules
- Ensure user is authenticated before writing data

### Google Sign-In not working

- Enable Google Sign-In in Firebase Console
- Add SHA-1 certificate to Firebase (Android)
- Configure OAuth consent screen

### Build errors on Android

- Ensure `minSdkVersion` is at least 21
- Add google-services plugin to gradle files
- Run `flutter clean` then `flutter pub get`

## 📚 Additional Resources

- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase Security Rules](https://firebase.google.com/docs/rules)
- [Firebase Auth Documentation](https://firebase.google.com/docs/auth)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)

---

**Note**: The app currently uses placeholder Firebase credentials. Run `flutterfire configure` to set up your own Firebase project and enable all backend features!
