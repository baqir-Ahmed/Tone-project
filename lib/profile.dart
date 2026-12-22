import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'constant.dart';
import 'auth.dart';
import 'models.dart';
import 'firebase.dart';
import 'details.dart';


// Favorites Screen

class FavoritesScreen extends StatefulWidget {
  @override
  _FavoritesScreenState createState() =>
      _FavoritesScreenState();
}


class _FavoritesScreenState
    extends State<FavoritesScreen> {

  MusicDatabase musicDatabase = MusicDatabase();

  List<Song> songs = [];
  List<Album> albums = [];

  bool isLoading = true;
  String errorMessage = '';


  @override
  void initState() {
    super.initState();

    loadFavorites();
  }


  // Load Favorites

  Future<void> loadFavorites() async {

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {

      songs = await musicDatabase.getFavoriteSongs();

      albums = await musicDatabase.getFavoriteAlbums();

    } catch (e) {

      print(e);

      if (mounted) {
        setState(() {
          errorMessage = 'Could not load favorites.';
        });
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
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
                  'Favorites',
                  style: TextStyle(
                    color: kPrimaryTextColor,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            Text(
              'Your favorite music.',
              style: TextStyle(
                color: kSecondaryTextColor,
                fontSize: 16,
              ),
            ),

            SizedBox(height: 32),

            // Loading

            if (isLoading)
              Center(
                child: Text(
                  'Loading favorites...',
                  style: TextStyle(
                    color: kPrimaryColor,
                    fontSize: 18,
                  ),
                ),
              ),

            // Error Message

            if (!isLoading && errorMessage != '')
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red,
                ),
              ),

            if (!isLoading && errorMessage != '')
              ElevatedButton(
                onPressed: () {
                  loadFavorites();
                },
                child: Text('Retry'),
              ),

            // Favorite Songs

            if (!isLoading && errorMessage == '')
              Text(
                'Songs',
                style: TextStyle(
                  color: kPrimaryTextColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (!isLoading && errorMessage == '')
              SizedBox(height: 16),

            if (!isLoading &&
                errorMessage == '' &&
                songs.isEmpty)
              emptyFavorites(
                Icons.music_note,
                'No favorite songs yet.',
              ),

            if (!isLoading && errorMessage == '')
              for (int i = 0; i < songs.length; i++)
                favoriteItem(
                  songs[i],
                  true,
                ),

            if (!isLoading && errorMessage == '')
              SizedBox(height: 32),

            // Favorite Albums

            if (!isLoading && errorMessage == '')
              Text(
                'Albums',
                style: TextStyle(
                  color: kPrimaryTextColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (!isLoading && errorMessage == '')
              SizedBox(height: 16),

            if (!isLoading &&
                errorMessage == '' &&
                albums.isEmpty)
              emptyFavorites(
                Icons.album,
                'No favorite albums yet.',
              ),

            if (!isLoading && errorMessage == '')
              for (int i = 0; i < albums.length; i++)
                favoriteItem(
                  albums[i],
                  false,
                ),
          ],
        ),
      ),
    );
  }


  // Favorite Music Item

  Widget favoriteItem(
    Music music,
    bool isSong,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () async {

          if (isSong) {

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SongDetailsScreen(
                  song: music as Song,
                ),
              ),
            );

          } else {

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AlbumDetailsScreen(
                  album: music as Album,
                ),
              ),
            );
          }

          if (mounted) {
            loadFavorites();
          }
        },

        child: Container(
          decoration: BoxDecoration(
            color: kSurfaceColor,
            borderRadius: BorderRadius.circular(16),
          ),

          child: ListTile(
            leading: ClipRRect(
              borderRadius:
                  BorderRadius.circular(12),

              child: music.artwork == ''

                  ? Container(
                      width: 55,
                      height: 55,
                      color: kBackgroundColor,
                      child: Icon(
                        isSong
                            ? Icons.music_note
                            : Icons.album,
                        color: kPrimaryColor,
                      ),
                    )

                  : Image.network(
                      music.artwork,
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,
                    ),
            ),

            title: Text(
              music.name,
              style: TextStyle(
                color: kPrimaryTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),

            subtitle: Text(
              music.artist,
              style: TextStyle(
                color: kSecondaryTextColor,
              ),
            ),

            trailing: Icon(
              Icons.favorite,
              color: kPrimaryColor,
            ),
          ),
        ),
      ),
    );
  }


  // Empty Favorites

  Widget emptyFavorites(
    IconData icon,
    String message,
  ) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [

          Icon(
            icon,
            color: kPrimaryColor,
            size: 45,
          ),

          SizedBox(height: 12),

          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kSecondaryTextColor,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}


// Profile Screen

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() =>
      _ProfileScreenState();
}


class _ProfileScreenState
    extends State<ProfileScreen> {

  final _auth = FirebaseAuth.instance;

  bool isLoading = false;
  String errorMessage = '';


  Future<void> signOut() async {

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {

      await _auth.signOut();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => LoginScreen(),
          ),
          (route) => false,
        );
      }

    } catch (e) {

      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Sign out failed.';
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {

    final user = _auth.currentUser;

    String username =
        user?.displayName ?? 'Music Lover';

    String email =
        user?.email ?? '';

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(24),
          children: [

            Row(
              children: [

                IconButton(
                  onPressed: () {
                    if (!isLoading) {
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(
                    Icons.arrow_back_ios,
                    color: kPrimaryColor,
                  ),
                ),

                Text(
                  'Profile',
                  style: TextStyle(
                    color: kPrimaryTextColor,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 32),

            Center(
              child: CircleAvatar(
                radius: 55,
                backgroundColor: kSurfaceColor,
                child: Icon(
                  Icons.person,
                  color: kPrimaryColor,
                  size: 60,
                ),
              ),
            ),

            SizedBox(height: 20),

            Text(
              username,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            Text(
              email,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kSecondaryTextColor,
                fontSize: 16,
              ),
            ),

            SizedBox(height: 40),

            Text(
              'Account',
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 16),

            accountItem(
              Icons.person_outline,
              'Username',
              username,
            ),

            SizedBox(height: 12),

            accountItem(
              Icons.email_outlined,
              'Email',
              email,
            ),

            SizedBox(height: 12),

            GestureDetector(
              onTap: () {
                if (!isLoading) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          FavoritesScreen(),
                    ),
                  );
                }
              },

              child: Container(
                decoration: BoxDecoration(
                  color: kSurfaceColor,
                  borderRadius:
                      BorderRadius.circular(16),
                ),

                child: ListTile(
                  leading: Icon(
                    Icons.favorite_border,
                    color: kPrimaryColor,
                  ),

                  title: Text(
                    'My Favorites',
                    style: TextStyle(
                      color: kPrimaryTextColor,
                    ),
                  ),

                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: kSecondaryTextColor,
                    size: 18,
                  ),
                ),
              ),
            ),

            SizedBox(height: 40),

            if (errorMessage != '')
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red,
                ),
              ),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  if (!isLoading) {
                    signOut();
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
                  isLoading
                      ? 'Please wait...'
                      : 'Sign Out',
                  style: TextStyle(
                    color: kBackgroundColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget accountItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),

      child: ListTile(
        leading: Icon(
          icon,
          color: kPrimaryColor,
        ),

        title: Text(
          title,
          style: TextStyle(
            color: kSecondaryTextColor,
          ),
        ),

        subtitle: Text(
          value,
          style: TextStyle(
            color: kPrimaryTextColor,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}