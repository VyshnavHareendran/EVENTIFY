# Firebase Setup Guide

Since you have the Firebase credentials for this project, you will need to finish the Firebase initialization. The base `firebase_core` package has already been added to the project dependencies.

Please follow these steps to connect this Flutter app to your Firebase project:

## Prerequisites

1.  **Firebase CLI**: You must have the Firebase CLI installed.
    *   If you don't have it, install it via npm: `npm install -g firebase-tools`
    *   *Or* download the standalone binary from the [Firebase documentation](https://firebase.google.com/docs/cli).
2.  **Flutter SDK**: Ensure you have Flutter installed and `flutter` is in your system PATH.

## Step-by-Step Instructions

### 1. Log in to Firebase

Open a terminal and run the following command to log in with the Google account that has access to the Firebase project:

```bash
firebase login
```
*(If you are already logged in, you can verify your account by running `firebase login --reauth` or `firebase projects:list`)*

### 2. Install the FlutterFire CLI

The FlutterFire CLI is a tool that automatically configures your Flutter app to connect to Firebase. Install it by running:

```bash
dart pub global activate flutterfire_cli
```

### 3. Configure the Project

Navigate to the root directory of this Flutter project (`eventify`) in your terminal, and run the configuration wizard:

```bash
flutterfire configure
```

The wizard will prompt you to:
1.  Select the Firebase project from your account.
2.  Select the platforms you want to support (e.g., Android, iOS, Web).

This tool will automatically:
*   Register the apps in your Firebase project.
*   Download the appropriate configuration files (like `google-services.json` for Android and `GoogleService-Info.plist` for iOS).
*   Generate a `lib/firebase_options.dart` file containing your Firebase options.

### 4. Update the Entry Point (main.dart)

Once the configuration is complete, you need to initialize Firebase in the app's entry point.
*(If this has already been done, you can check `lib/main.dart` to verify).*

Open `lib/main.dart` and ensure the `main` function looks like this:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp()); // Or whatever your root widget is named
}
```

### 5. Final Checks

1.  Run `flutter clean`
2.  Run `flutter pub get`
3.  Run the app on your preferred emulator/device: `flutter run`

If the app builds and runs without crashing, Firebase is successfully connected! You can now commit the generated layout and configuration files to the repository.
