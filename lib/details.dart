import 'package:flutter/material.dart';
import 'constant.dart';
import 'models.dart';
import 'api.dart';
import 'firebase.dart';


// Song Details Screen

class SongDetailsScreen extends StatelessWidget {
  final Song song;

  SongDetailsScreen({
    required this.song,
  });

  @override
  Widget build(BuildContext context) {
    return MusicDetailsScreen(
      music: song,
      isSong: true,
      albumName: song.albumName,
      duration: song.duration,
    );
  }
}


// Album Details Screen

class AlbumDetailsScreen extends StatelessWidget {
  final Album album;

  AlbumDetailsScreen({
    required this.album,
  });

  @override
  Widget build(BuildContext context) {
    return MusicDetailsScreen(
      music: album,
      isSong: false,
      trackCount: album.trackCount,
    );
  }
}


// Shared Music Details Screen

class MusicDetailsScreen extends StatefulWidget {
  final Music music;
  final bool isSong;
  final String albumName;
  final int duration;
  final int trackCount;

  MusicDetailsScreen({
    required this.music,
    required this.isSong,
    this.albumName = '',
    this.duration = 0,
    this.trackCount = 0,
  });

  @override
  _MusicDetailsScreenState createState() =>
      _MusicDetailsScreenState();
}


class _MusicDetailsScreenState
    extends State<MusicDetailsScreen> {

  int rating = 0;
  double averageRating = 0;

  bool isFavorite = false;
  bool isFavoriteLoading = true;
  bool favoriteReady = false;

  String favoriteError = '';

  bool isLoading = false;
  bool isReviewsLoading = true;
  bool isSavingRating = false;
  bool reviewsReady = false;

  String reviewMessage = '';

  MusicDatabase musicDatabase = MusicDatabase();
  MusicAPI musicAPI = MusicAPI();

  List<Song> tracks = [];

  List<Map<String, dynamic>> reviews = [];

  TextEditingController reviewController =
      TextEditingController();


  @override
  void initState() {
    super.initState();

    loadFavorite();
    loadReviews();

    if (!widget.isSong) {
      loadTracks();
    }
  }


  // Load Reviews

  Future<void> loadReviews() async {

    setState(() {
      isReviewsLoading = true;
      reviewMessage = '';
    });

    try {

      final userReview =
          await musicDatabase.getUserReview(
        widget.music.id,
        widget.isSong,
      );

      final allReviews =
          await musicDatabase.getReviews(
        widget.music.id,
        widget.isSong,
      );

      if (mounted) {
        setState(() {

          reviews = allReviews;

          averageRating =
              musicDatabase.getAverageRating(reviews);

          if (userReview != null) {

            rating = userReview['rating'];

            reviewController.text =
                userReview['review'];

          } else {

            rating = 0;
            reviewController.clear();
          }

          reviewsReady = true;
          isReviewsLoading = false;
        });
      }

    } catch (e) {

      print(e);

      if (mounted) {
        setState(() {
          reviewsReady = false;
          isReviewsLoading = false;
          reviewMessage = 'Could not load reviews.';
        });
      }
    }
  }


  // Save Rating and Review

  Future<void> saveRating() async {

    if (isSavingRating || isReviewsLoading) {
      return;
    }

    if (!reviewsReady) {
      await loadReviews();
      return;
    }

    if (rating == 0) {
      setState(() {
        reviewMessage = 'Please select a rating.';
      });

      return;
    }

    setState(() {
      isSavingRating = true;
      reviewMessage = '';
    });

    try {

      await musicDatabase.saveReview(
        widget.music.id,
        widget.isSong,
        rating,
        reviewController.text,
      );

    } catch (e) {

      print(e);

      if (mounted) {
        setState(() {
          isSavingRating = false;
          reviewMessage = 'Could not save rating.';
        });
      }

      return;
    }

    if (mounted) {

      await loadReviews();

      if (mounted) {
        setState(() {
          isSavingRating = false;

          if (reviewsReady) {
            reviewMessage = 'Rating saved successfully.';
          } else {
            reviewMessage =
                'Rating saved. Could not refresh reviews.';
          }
        });
      }
    }
  }


  // Load Favorite

  Future<void> loadFavorite() async {

    try {

      bool saved = await musicDatabase.checkFavorite(
        widget.music.id,
        widget.isSong,
      );

      if (mounted) {
        setState(() {
          isFavorite = saved;
          favoriteReady = true;
          isFavoriteLoading = false;
          favoriteError = '';
        });
      }

    } catch (e) {

      print(e);

      if (mounted) {
        setState(() {
          isFavoriteLoading = false;
          favoriteReady = false;
          favoriteError =
              'Could not load favorite. Tap heart to retry.';
        });
      }
    }
  }


  // Add or Remove Favorite

  Future<void> toggleFavorite() async {

    if (isFavoriteLoading) return;

    setState(() {
      isFavoriteLoading = true;
      favoriteError = '';
    });

    if (!favoriteReady) {
      await loadFavorite();
      return;
    }

    try {

      if (isFavorite) {

        await musicDatabase.removeFavorite(
          widget.music.id,
          widget.isSong,
        );

      } else {

        await musicDatabase.addFavorite(
          widget.music,
          widget.isSong,
        );
      }

      if (mounted) {
        setState(() {
          isFavorite = !isFavorite;
          isFavoriteLoading = false;
        });
      }

    } catch (e) {

      print(e);

      if (mounted) {
        setState(() {
          isFavoriteLoading = false;
          favoriteReady = false;
          favoriteError =
              'Could not save favorite. Tap heart to retry.';
        });
      }
    }
  }


  // Load Album Tracks

  Future<void> loadTracks() async {

    setState(() {
      isLoading = true;
    });

    try {

      tracks = await musicAPI.getAlbumTracks(
        widget.music.id,
      );

    } catch (e) {

      print(e);
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }


  // Format Release Year

  String formatYear(String date) {

    if (date.length >= 4) {
      return date.substring(0, 4);
    }

    return 'Unknown';
  }


  // Format Song Duration

  String formatDuration(int milliseconds) {

    if (milliseconds == 0) {
      return 'Unknown';
    }

    int totalSeconds = milliseconds ~/ 1000;

    int minutes = totalSeconds ~/ 60;

    int seconds = totalSeconds % 60;

    if (seconds < 10) {
      return '$minutes:0$seconds';
    }

    return '$minutes:$seconds';
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(24),
          children: [

            // Header

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [

                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.arrow_back_ios,
                    color: kPrimaryColor,
                  ),
                ),

                Text(
                  widget.isSong
                      ? 'Song Details'
                      : 'Album Details',
                  style: TextStyle(
                    color: kPrimaryTextColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  onPressed: () {
                    toggleFavorite();
                  },
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: kPrimaryColor,
                  ),
                ),
              ],
            ),

            SizedBox(height: 24),

            if (favoriteError != '')
              Text(
                favoriteError,
                style: TextStyle(
                  color: kSecondaryTextColor,
                ),
              ),

            // API Artwork

            Center(
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(20),

                child: widget.music.artwork == ''

                    ? Container(
                        width: 220,
                        height: 220,
                        color: kSurfaceColor,
                        child: Icon(
                          widget.isSong
                              ? Icons.music_note
                              : Icons.album,
                          color: kPrimaryColor,
                          size: 100,
                        ),
                      )

                    : Image.network(
                        widget.music.artwork,
                        width: 220,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
              ),
            ),

            SizedBox(height: 24),

            // Music Name

            Text(
              widget.music.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            // Artist Name

            Text(
              widget.music.artist,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kSecondaryTextColor,
                fontSize: 18,
              ),
            ),

            SizedBox(height: 24),

            // Community Rating

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [

                Icon(
                  Icons.star,
                  color: kRatingColor,
                ),

                SizedBox(width: 8),

                Text(
                  isReviewsLoading
                      ? 'Loading ratings...'
                      : !reviewsReady
                          ? 'Ratings unavailable'
                          : reviews.isEmpty
                              ? 'No ratings yet'
                              : '${averageRating.toStringAsFixed(1)} / 5',
                  style: TextStyle(
                    color: kRatingColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            if (!isReviewsLoading && reviewsReady)
              SizedBox(height: 8),

            if (!isReviewsLoading && reviewsReady)
              Text(
                '${reviews.length} ratings',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 14,
                ),
              ),

            SizedBox(height: 32),

            // Music Information

            Text(
              widget.isSong
                  ? 'Song Information'
                  : 'Album Information',
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 16),

            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kSurfaceColor,
                borderRadius:
                    BorderRadius.circular(16),
              ),

              child: Column(
                children: [

                  if (widget.isSong)
                    informationRow(
                      'Album',
                      widget.albumName,
                    ),

                  informationRow(
                    'Artist',
                    widget.music.artist,
                  ),

                  informationRow(
                    'Genre',
                    widget.music.genre,
                  ),

                  informationRow(
                    'Release Year',
                    formatYear(
                      widget.music.releaseDate,
                    ),
                  ),

                  if (widget.isSong)
                    informationRow(
                      'Duration',
                      formatDuration(
                        widget.duration,
                      ),
                    ),

                  if (!widget.isSong)
                    informationRow(
                      'Total Tracks',
                      '${widget.trackCount}',
                    ),
                ],
              ),
            ),

            SizedBox(height: 32),

            // Personal Rating

            Text(
              widget.isSong
                  ? 'Rate this song'
                  : 'Rate this album',
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 12),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                ratingStar(1),
                ratingStar(2),
                ratingStar(3),
                ratingStar(4),
                ratingStar(5),
              ],
            ),

            SizedBox(height: 8),

            Text(
              '$rating / 5',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kRatingColor,
                fontSize: 18,
              ),
            ),

            SizedBox(height: 24),

            // Personal Review

            Text(
              'Your Review',
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 12),

            TextField(
              controller: reviewController,

              enabled: reviewsReady &&
                  !isReviewsLoading &&
                  !isSavingRating,

              style: TextStyle(
                color: kPrimaryTextColor,
              ),

              decoration: InputDecoration(
                hintText: 'Write your thoughts...',
                hintStyle: TextStyle(
                  color: kSecondaryTextColor,
                ),
                filled: true,
                fillColor: kSurfaceColor,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),

            SizedBox(height: 20),

            // Save Rating Button

            SizedBox(
              height: 55,
              child: ElevatedButton(

                onPressed: () {
                  if (!isSavingRating &&
                      !isReviewsLoading) {
                    saveRating();
                  }
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),

                child: Text(
                  isSavingRating
                      ? 'Saving...'
                      : isReviewsLoading
                          ? 'Loading...'
                          : !reviewsReady
                              ? 'Retry'
                              : 'Save Rating',

                  style: TextStyle(
                    color: kBackgroundColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            if (reviewMessage != '')
              SizedBox(height: 12),

            if (reviewMessage != '')
              Text(
                reviewMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 14,
                ),
              ),

            // Real Album Tracks

            if (!widget.isSong)
              SizedBox(height: 32),

            if (!widget.isSong)
              Text(
                'Tracks',
                style: TextStyle(
                  color: kPrimaryTextColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (!widget.isSong)
              SizedBox(height: 16),

            if (!widget.isSong && isLoading)
              Center(
                child: Text(
                  'Loading tracks...',
                  style: TextStyle(
                    color: kPrimaryColor,
                  ),
                ),
              ),

            if (!widget.isSong &&
                !isLoading &&
                tracks.isEmpty)
              Text(
                'No tracks available.',
                style: TextStyle(
                  color: kSecondaryTextColor,
                ),
              ),

            if (!widget.isSong && !isLoading)
              for (int i = 0; i < tracks.length; i++)
                albumTrack(
                  tracks[i],
                  i + 1,
                ),

            SizedBox(height: 32),

            // Community Reviews

            Text(
              'Community Reviews',
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 16),

            if (isReviewsLoading)
              Center(
                child: Text(
                  'Loading reviews...',
                  style: TextStyle(
                    color: kPrimaryColor,
                  ),
                ),
              ),

            if (!isReviewsLoading && !reviewsReady)
              Text(
                'Reviews unavailable.',
                style: TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 16,
                ),
              ),

            if (!isReviewsLoading &&
                reviewsReady &&
                reviews.isEmpty)
              Text(
                'No reviews yet.',
                style: TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 16,
                ),
              ),

            if (!isReviewsLoading && reviewsReady)
              for (int i = 0; i < reviews.length; i++)
                reviewItem(reviews[i]),
          ],
        ),
      ),
    );
  }


  // Reusable Review Item

  Widget reviewItem(Map<String, dynamic> review) {

    return Padding(
      padding: EdgeInsets.only(bottom: 12),

      child: Container(
        padding: EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: kSurfaceColor,
          borderRadius: BorderRadius.circular(16),
        ),

        child: Column(
          children: [

            Row(
              children: [

                Icon(
                  Icons.person_outline,
                  color: kPrimaryColor,
                ),

                SizedBox(width: 8),

                Expanded(
                  child: Text(
                    review['username'] ?? 'Music Lover',
                    style: TextStyle(
                      color: kPrimaryTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Icon(
                  Icons.star,
                  color: kRatingColor,
                ),

                SizedBox(width: 4),

                Text(
                  '${review['rating']} / 5',
                  style: TextStyle(
                    color: kRatingColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            if (review['review'] != null &&
                review['review'] != '')
              SizedBox(height: 12),

            if (review['review'] != null &&
                review['review'] != '')
              Row(
                children: [
                  Expanded(
                    child: Text(
                      review['review'],
                      style: TextStyle(
                        color: kSecondaryTextColor,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }


  // Reusable Information Row

  Widget informationRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 8,
      ),

      child: Row(
        children: [

          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: kSecondaryTextColor,
                fontSize: 15,
              ),
            ),
          ),

          SizedBox(width: 12),

          Expanded(
            child: Text(
              value == '' ? 'Unknown' : value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }


  // Reusable Rating Star

  Widget ratingStar(int value) {
    return IconButton(

      onPressed: () {
        if (reviewsReady &&
            !isReviewsLoading &&
            !isSavingRating) {

          setState(() {
            rating = value;
            reviewMessage = '';
          });
        }
      },

      icon: Icon(
        value <= rating
            ? Icons.star
            : Icons.star_border,
        color: kRatingColor,
        size: 32,
      ),
    );
  }


  // Reusable Album Track

  Widget albumTrack(Song song, int number) {
    return GestureDetector(

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SongDetailsScreen(song: song),
          ),
        );
      },

      child: ListTile(

        leading: Text(
          '$number',
          style: TextStyle(
            color: kSecondaryTextColor,
            fontSize: 18,
          ),
        ),

        title: Text(
          song.name,
          style: TextStyle(
            color: kPrimaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          song.artist,
          style: TextStyle(
            color: kSecondaryTextColor,
          ),
        ),

        trailing: Text(
          formatDuration(song.duration),
          style: TextStyle(
            color: kSecondaryTextColor,
          ),
        ),
      ),
    );
  }


  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }
}