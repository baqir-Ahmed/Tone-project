# Tone — Music Discovery and Rating App

## Project Overview

Tone is a Flutter mobile application that allows users to discover, search, rate, and review songs and albums using real music data.

## Main Features

- User registration and login.
- Discover trending songs and albums.
- Search for songs and albums.
- View music information and album tracks.
- Add and remove favorite music.
- Rate songs and albums.
- Write and view community reviews.
- View user profile and sign out.

## Technologies

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- iTunes Search API
- Apple Music RSS API

## Database

Cloud Firestore is used to store and retrieve user favorites, ratings, and reviews.

Firebase Authentication manages user accounts. Each user has a personal favorites collection and can submit or update one review per song or album.

## API Integration

The application uses the iTunes Search and Lookup APIs to retrieve music information and the Apple Marketing Tools RSS API to discover trending music.

JSON responses are processed and converted into Song and Album objects.

## Object-Oriented Programming

The application uses a parent Music class and two child classes, Song and Album, to share common properties and reduce code duplication.

Separate classes manage API requests and database operations.

## Project Structure

```
lib/
├── main.dart
├── constant.dart
├── models.dart
├── api.dart
├── auth.dart
├── home.dart
├── details.dart
├── profile.dart
└── firebase.dart
```

## How to Run

1. Install Flutter and configure an Android device.
2. Clone the repository.
3. Open the project in VS Code.
4. Configure Firebase for Android and enable Email/Password Authentication and Cloud Firestore.
5. Install the required dependencies:

```bash
flutter pub get
```

6. Run the application:

```bash
flutter run
```

## Course

Mobile Application Development

Al-Nahrain University — College of Information Engineering