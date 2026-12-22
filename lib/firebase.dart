import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';

class MusicDatabase {

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;


  // Get Favorites Collection

  CollectionReference<Map<String, dynamic>>
      getFavoritesCollection() {
    return _db
        .collection('users')
        .doc(_auth.currentUser!.uid)
        .collection('favorites');
  }


  // Get Music Document ID

  String getMusicId(int id, bool isSong) {
    if (isSong) {
      return 'song_$id';
    } else {
      return 'album_$id';
    }
  }


  // Add Favorite

  Future<void> addFavorite(
    Music music,
    bool isSong,
  ) async {

    String musicId = getMusicId(music.id, isSong);

    await getFavoritesCollection()
        .doc(musicId)
        .set({

      'id': music.id,
      'name': music.name,
      'artist': music.artist,
      'artwork': music.artwork,
      'genre': music.genre,
      'releaseDate': music.releaseDate,
      'isSong': isSong,

      'albumName':
          isSong ? (music as Song).albumName : '',

      'duration':
          isSong ? (music as Song).duration : 0,

      'trackCount':
          isSong ? 0 : (music as Album).trackCount,
    });
  }


  // Remove Favorite

  Future<void> removeFavorite(
    int id,
    bool isSong,
  ) async {

    String musicId = getMusicId(id, isSong);

    await getFavoritesCollection()
        .doc(musicId)
        .delete();
  }


  // Check Favorite

  Future<bool> checkFavorite(
    int id,
    bool isSong,
  ) async {

    String musicId = getMusicId(id, isSong);

    final document = await getFavoritesCollection()
        .doc(musicId)
        .get();

    return document.exists;
  }


  // Get Favorite Songs

  Future<List<Song>> getFavoriteSongs() async {

    List<Song> songs = [];

    final result =
        await getFavoritesCollection().get();

    for (var document in result.docs) {

      final data = document.data();

      if (data['isSong'] == true) {

        songs.add(
          Song(
            id: data['id'],
            name: data['name'],
            artist: data['artist'],
            artwork: data['artwork'],
            genre: data['genre'],
            releaseDate: data['releaseDate'],
            albumName: data['albumName'],
            duration: data['duration'],
          ),
        );
      }
    }

    return songs;
  }


  // Get Favorite Albums

  Future<List<Album>> getFavoriteAlbums() async {

    List<Album> albums = [];

    final result =
        await getFavoritesCollection().get();

    for (var document in result.docs) {

      final data = document.data();

      if (data['isSong'] == false) {

        albums.add(
          Album(
            id: data['id'],
            name: data['name'],
            artist: data['artist'],
            artwork: data['artwork'],
            genre: data['genre'],
            releaseDate: data['releaseDate'],
            trackCount: data['trackCount'],
          ),
        );
      }
    }

    return albums;
  }


  // Get Reviews Collection

  CollectionReference<Map<String, dynamic>>
      getReviewsCollection(
    int id,
    bool isSong,
  ) {

    String musicId = getMusicId(id, isSong);

    return _db
        .collection('music')
        .doc(musicId)
        .collection('reviews');
  }


  // Save Rating and Review

  Future<void> saveReview(
    int id,
    bool isSong,
    int rating,
    String review,
  ) async {

    final user = _auth.currentUser!;

    await getReviewsCollection(id, isSong)
        .doc(user.uid)
        .set({

      'username':
          user.displayName ?? 'Music Lover',

      'rating': rating,

      'review': review,
    });
  }


  // Get Current User Review

  Future<Map<String, dynamic>?> getUserReview(
    int id,
    bool isSong,
  ) async {

    final document =
        await getReviewsCollection(id, isSong)
            .doc(_auth.currentUser!.uid)
            .get();

    if (document.exists) {
      return document.data();
    }

    return null;
  }


  // Get All Reviews

  Future<List<Map<String, dynamic>>> getReviews(
    int id,
    bool isSong,
  ) async {

    List<Map<String, dynamic>> reviews = [];

    final result =
        await getReviewsCollection(id, isSong)
            .get();

    for (var document in result.docs) {

      reviews.add(document.data());
    }

    return reviews;
  }


  // Calculate Average Rating

  double getAverageRating(
    List<Map<String, dynamic>> reviews,
  ) {

    if (reviews.isEmpty) {
      return 0;
    }

    int total = 0;

    for (var review in reviews) {

      total = total + (review['rating'] as int);
    }

    return total / reviews.length;
  }
}