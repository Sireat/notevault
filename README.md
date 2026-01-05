# NoteVault

A Flutter Notes application with Firebase Authentication and Firestore, featuring secure CRUD operations, offline handling, and user session persistence.

## Features

- **Authentication**
  - Sign up with email and password
  - Login with email and password
  - Logout functionality
  - Session persistence (user stays logged in after app restart)

- **Notes Management (CRUD)**
  - Create notes
  - View list of notes
  - Edit notes
  - Delete notes
  - Real-time updates

- **Security**
  - User isolation (users can only access their own notes)
  - Firestore security rules enforcement
  - Client-side filtering for additional security

- **Offline Handling**
  - App doesn't crash when offline
  - Shows user-friendly error messages
  - Firestore offline persistence enabled

## Tech Stack

- **Flutter** - UI framework
- **Firebase Authentication** - User authentication
- **Cloud Firestore** - NoSQL database
- **BLoC Pattern** - State management
- **Equatable** - Value equality

## Prerequisites

- Flutter SDK (3.10.4 or higher)
- Android Studio / VS Code with Flutter extensions
- Firebase project configured
- Android device/emulator for testing

## Firebase Console Setup

### 1. Enable Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `calm-pagoda-422706-t0`
3. Navigate to **Authentication** → **Sign-in method**
4. Enable **Email/Password** provider
5. Click **Save**

### 2. Create Firestore Database

1. Go to **Firestore Database** in Firebase Console
2. Click **Create database**
3. Start in **test mode** (we'll add security rules)
4. Choose a location (e.g., `us-central1`)
5. Click **Enable**

### 3. Set Firestore Security Rules

1. Go to **Firestore Database** → **Rules** tab
2. Replace the default rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /notes/{noteId} {
      // Users can only read/write their own notes
      allow read, write: if request.auth != null && request.auth.uid == resource.data.user_id;
      // Users can create notes with their own user_id
      allow create: if request.auth != null && request.auth.uid == request.resource.data.user_id;
    }
  }
}
```

3. Click **Publish**

### 4. Create Firestore Index

The app requires a composite index for querying notes by `user_id` and ordering by `updated_at`.

**Option 1: Create Index via Error Link (Recommended)**
1. Run the app and attempt to view notes
2. When you see the error message, click the link provided in the error
3. This will take you directly to the Firebase Console with the index pre-configured
4. Click **Create Index** and wait for it to build (usually takes 1-2 minutes)

**Option 2: Create Index Manually**
1. Go to **Firestore Database** → **Indexes** tab in Firebase Console
2. Click **Create Index**
3. Configure the index:
   - **Collection ID**: `notes`
   - **Fields to index**:
     - `user_id` (Ascending)
     - `updated_at` (Descending)
   - **Query scope**: Collection
4. Click **Create** and wait for the index to build

**Note**: The app will work without the index, but queries will be slower. The index is required for optimal performance.

### 5. Offline Persistence

Firestore automatically enables offline persistence for mobile apps. No additional configuration is needed.

## Project Setup

1. **Clone the repository** (if applicable) or navigate to the project directory:
   ```bash
   cd notevault
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify Firebase configuration**:
   - Ensure `lib/firebase_options.dart` exists (already configured)
   - Ensure `android/app/google-services.json` exists (already configured)

## Running the App

### Run on Android Device/Emulator

```bash
flutter run
```

### Run in Release Mode

```bash
flutter run --release
```

## Building APK

To build a release APK:

```bash
flutter build apk --release
```

The APK will be generated at:
```
build/app/outputs/flutter-apk/app-release.apk
```

## Database Schema

### Firestore Collection: `notes`

Each document in the `notes` collection has the following structure:

```json
{
  "id": "auto-generated-document-id",
  "title": "Note title",
  "content": "Note content",
  "user_id": "firebase-auth-user-uid",
  "created_at": Timestamp,
  "updated_at": Timestamp
}
```

### Field Descriptions

- **id**: Auto-generated Firestore document ID
- **title**: Note title (required, non-empty)
- **content**: Note content (required, non-empty)
- **user_id**: Firebase Authentication UID of the note owner (automatically set)
- **created_at**: Timestamp when the note was created (automatically set)
- **updated_at**: Timestamp when the note was last updated (automatically updated)

### Query Pattern

All queries filter notes by `user_id` to ensure user isolation:
```dart
.where('user_id', isEqualTo: currentUserId)
.orderBy('updated_at', descending: true)
```

## Authentication Approach

### Implementation

- **Firebase Authentication** is used for user management
- **Email/Password** authentication method
- Session persistence is handled automatically by Firebase Auth
- Auth state is managed using BLoC pattern

### Session Persistence

- Firebase Auth automatically persists user sessions
- On app restart, `FirebaseAuth.instance.currentUser` returns the authenticated user if session is valid
- Auth state changes are listened to via `authStateChanges()` stream
- Users remain logged in until they explicitly log out or session expires

### Security

1. **Firestore Security Rules**: Enforce user isolation at database level
2. **Client-side Filtering**: Additional layer of security in repository (all queries filter by `user_id`)
3. **Authentication Required**: All operations require authenticated user

## Offline Handling

### Implementation

- **Firestore Offline Persistence**: Automatically enabled for mobile apps
- **Error Handling**: Try-catch blocks in repository methods catch network errors
- **User-Friendly Messages**: Error messages clearly indicate network issues
- **Graceful Degradation**: App doesn't crash when offline, shows appropriate error states

### Error Messages

When offline or network errors occur:
- Authentication errors show: "Network error. Please check your connection."
- Firestore errors show: "Network error. Please check your connection." or "Service unavailable. Please check your connection."

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── common/
│   ├── blocs/              # Shared BLoCs (if any)
│   ├── network/            # Network configuration
│   │   └── firebase_service.dart
│   ├── res/                # Resources
│   │   ├── colors.dart     # All app colors
│   │   └── strings.dart    # String constants
│   ├── routes/             # App routing
│   │   └── app_router.dart
│   ├── shared_preferences/ # Shared preferences utilities
│   ├── themes/             # Theme configuration
│   │   └── app_theme.dart
│   ├── utils/              # Utility functions
│   │   └── validators.dart
│   └── widgets/            # Reusable widgets
│       ├── loading_widget.dart
│       └── error_widget.dart
└── features/
    ├── auth/
    │   ├── bloc/
    │   │   ├── auth_bloc.dart
    │   │   ├── auth_event.dart
    │   │   └── auth_state.dart
    │   ├── repository/
    │   │   └── auth_repository.dart
    │   └── presentation/
    │       ├── screen/
    │       │   ├── login_screen.dart
    │       │   └── signup_screen.dart
    │       └── widget/
    │           └── auth_text_field.dart
    └── notes/
        ├── bloc/
        │   ├── notes_bloc.dart
        │   ├── notes_event.dart
        │   └── notes_state.dart
        ├── model/
        │   └── note_model.dart
        ├── repository/
        │   └── notes_repository.dart
        └── presentation/
            ├── screen/
            │   ├── notes_list_screen.dart
            │   └── note_edit_screen.dart
            └── widget/
                └── note_card.dart
```

## Assumptions and Trade-offs

### Assumptions

1. **Firebase Project**: Assumes Firebase project is already configured with Android app registered
2. **Internet Connection**: App requires internet for initial authentication and data sync
3. **User Experience**: Users understand they need internet for sign up/login, but can view cached notes offline

### Trade-offs

1. **Offline Handling**: 
   - Chose to show error messages rather than complex offline queue system
   - Firestore handles basic offline persistence automatically
   - Users can view cached notes offline but cannot create/edit/delete without connection

2. **State Management**:
   - Used BLoC pattern for scalability and testability
   - Real-time updates via Firestore streams for better UX

3. **Security**:
   - Dual-layer security (Firestore rules + client-side filtering)
   - Prioritized security over performance (additional query filtering)

## Testing Checklist

- [x] Sign up new user
- [x] Login existing user
- [x] Session persists after app restart
- [x] Create note
- [x] Edit note
- [x] Delete note
- [x] View notes list (only own notes)
- [x] Offline: App doesn't crash
- [x] Offline: Shows appropriate error message
- [x] Build APK successfully

## Troubleshooting

### Common Issues

1. **Firebase not initialized**
   - Ensure `firebase_options.dart` exists
   - Run `flutter pub get`

2. **Authentication errors**
   - Verify Email/Password is enabled in Firebase Console
   - Check internet connection

3. **Firestore permission errors**
   - Verify security rules are published
   - Check that user is authenticated

4. **Firestore Index Error (FAILED_PRECONDITION)**
   - **Error**: "The query requires an index"
   - **Solution**: Create the composite index as described in Step 4 of Firebase Console Setup
   - Click the link provided in the error message to create the index automatically
   - Wait 1-2 minutes for the index to build
   - Restart the app after the index is created

5. **Build errors**
   - Run `flutter clean`
   - Run `flutter pub get`
   - Ensure Android SDK is properly configured

## License

This project is for educational/demonstration purposes.
