import 'package:flutter/material.dart';
import 'constant.dart';
import 'details.dart';
import 'profile.dart';
import 'models.dart';
import 'api.dart';


class HomeScreen extends StatefulWidget {

  @override
  _HomeScreenState createState() =>
      _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {

  bool isSongs = true;
  bool isLoading = false;

  TextEditingController searchController =
      TextEditingController();

  MusicAPI musicAPI = MusicAPI();

  List<Song> songs = [];
  List<Album> albums = [];


  @override
  void initState() {
    super.initState();
    searchMusic();
  }


  // Load Trending Music or Search Results

  Future<void> searchMusic() async {

    setState(() {
      isLoading = true;
    });

    try {

      if (isSongs) {

        if (searchController.text == '') {

          songs = await musicAPI.getTrendingSongs();

        } else {

          songs = await musicAPI.searchSongs(
            searchController.text,
          );
        }

      } else {

        if (searchController.text == '') {

          albums = await musicAPI.getTrendingAlbums();

        } else {

          albums = await musicAPI.searchAlbums(
            searchController.text,
          );
        }
      }

    } catch (e) {
      print(e);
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
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [

              // Header

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [

                  Text(
                    'tone.',
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    children: [

                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  FavoritesScreen(),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.favorite_border,
                          color: kPrimaryColor,
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProfileScreen(),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.person_outline,
                          color: kPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 24),

              Text(
                'Discover your sound.',
                style: TextStyle(
                  color: kPrimaryTextColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Discover. Rate. Review.',
                style: TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 16,
                ),
              ),

              SizedBox(height: 24),

              // Search Bar

              Row(
                children: [

                  Expanded(
                    child: TextField(
                      controller: searchController,
                      style: TextStyle(
                        color: kPrimaryTextColor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search music...',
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
                  ),

                  SizedBox(width: 8),

                  IconButton(
                    onPressed: () {
                      if (!isLoading) {
                        searchMusic();
                      }
                    },
                    icon: Icon(
                      Icons.search,
                      color: kPrimaryColor,
                      size: 30,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // Songs and Albums Buttons

              Row(
                children: [

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {

                        if (!isLoading) {

                          setState(() {
                            isSongs = true;
                          });

                          searchMusic();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSongs
                            ? kPrimaryColor
                            : kSurfaceColor,
                      ),
                      child: Text(
                        'Songs',
                        style: TextStyle(
                          color: isSongs
                              ? kBackgroundColor
                              : kPrimaryTextColor,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {

                        if (!isLoading) {

                          setState(() {
                            isSongs = false;
                          });

                          searchMusic();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSongs
                            ? kSurfaceColor
                            : kPrimaryColor,
                      ),
                      child: Text(
                        'Albums',
                        style: TextStyle(
                          color: isSongs
                              ? kPrimaryTextColor
                              : kBackgroundColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // Section Title

              Text(
                searchController.text == ''
                    ? (isSongs
                        ? 'Trending Songs'
                        : 'Trending Albums')
                    : (isSongs
                        ? 'Song Results'
                        : 'Album Results'),
                style: TextStyle(
                  color: kPrimaryTextColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 16),

              // Music Results

              Expanded(
                child: isLoading

                    ? Center(
                        child: Text(
                          'Loading...',
                          style: TextStyle(
                            color: kPrimaryColor,
                            fontSize: 18,
                          ),
                        ),
                      )

                    : (isSongs
                        ? songs.isEmpty
                        : albums.isEmpty)

                        ? Center(
                            child: Text(
                              'No music available.',
                              style: TextStyle(
                                color: kSecondaryTextColor,
                                fontSize: 16,
                              ),
                            ),
                          )

                        : ListView.builder(
                            itemCount: isSongs
                                ? songs.length
                                : albums.length,

                            itemBuilder: (context, index) {

                              if (isSongs) {

                                return MusicTile(
                                  music: songs[index],
                                  isSong: true,
                                );

                              } else {

                                return MusicTile(
                                  music: albums[index],
                                  isSong: false,
                                );
                              }
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}


// Reusable Music Tile

class MusicTile extends StatelessWidget {

  final Music music;
  final bool isSong;

  MusicTile({
    required this.music,
    required this.isSong,
  });


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {

          if (isSong) {

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SongDetailsScreen(
                      song: music as Song,
                    ),
              ),
            );

          } else {

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AlbumDetailsScreen(
                      album: music as Album,
                    ),
              ),
            );
          }
        },

        child: ListTile(

          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: music.artwork == ''

                ? Container(
                    width: 55,
                    height: 55,
                    color: kSurfaceColor,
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
            Icons.arrow_forward_ios,
            color: kSecondaryTextColor,
            size: 18,
          ),
        ),
      ),
    );
  }
}