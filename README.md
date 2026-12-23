# Tone — Music Discovery and Rating App

## Overview

Tone is a application that allows users to discover, search, rate, and review songs and albums using real music data.

## Main Features

- User registration and login.
- Discover trending songs and albums.
- Search for songs and albums.
- View music information and album tracks.
- Add and remove favorite music.
- Rate songs and albums.
- Write and view community reviews.
- View user profile and sign out.

## API Integration

- **iTunes Search API**: https://itunes.apple.com/search
- **iTunes Lookup API**: https://itunes.apple.com/lookup
- **Apple Music RSS API**: https://rss.applemarketingtools.com/api/v2/us/music/most-played/25/songs.json

- **Request Method**: HTTP GET
- **Response Format**: JSON

## Database & Security Rules

- **Database**: Cloud Firestore
- **Authentication**: Firebase Authentication (Email and Password)
- **Favorites Path**: `users/{userId}/favorites/{musicId}`
- **Favorite Fields**: `id`, `name`, `artist`, `artwork`, `genre`, `releaseDate`, `isSong`, `albumName`, `duration`, `trackCount`.
- **Reviews Path**: `music/{musicId}/reviews/{userId}`
- **Review Fields**: `username`, `rating`, `review`.
- **Security Rules**:
  - Favorites can only be accessed and modified by their authenticated owner.
  - Ratings and reviews can be read by authenticated users.
  - Users can only create, update, or delete their own reviews.
  - Reviews must contain exactly three fields: `username`, `rating`, and `review`.
  - Username and review must be strings.
  - Rating must be an integer between 1 and 5.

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

1. Clone the repository.
2. Open the Flutter project.
3. Configure Firebase for Android and enable Email/Password Authentication and Cloud Firestore.
4. Run `flutter pub get`.
5. Connect an Android device or start an emulator.
6. Run `flutter run`.

## Course

Mobile Application 

Al-Nahrain University — College of Information Engineering
