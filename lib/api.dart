import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class MusicAPI {

  

  String getArtwork(String artwork) {
    return artwork.replaceAll(
      '100x100',
      '600x600',
    );
  }


  // Convert JSON to Song Object

  Song createSong(dynamic item) {
    return Song(
      id: item['trackId'],
      name: item['trackName'],
      artist: item['artistName'],
      artwork: getArtwork(
        item['artworkUrl100'] ?? '',
      ),
      albumName: item['collectionName'] ?? '',
      genre: item['primaryGenreName'] ?? '',
      releaseDate: item['releaseDate'] ?? '',
      duration: item['trackTimeMillis'] ?? 0,
    );
  }


  // Convert JSON to Album Object

  Album createAlbum(dynamic item) {
    return Album(
      id: item['collectionId'],
      name: item['collectionName'],
      artist: item['artistName'],
      artwork: getArtwork(
        item['artworkUrl100'] ?? '',
      ),
      trackCount: item['trackCount'] ?? 0,
      genre: item['primaryGenreName'] ?? '',
      releaseDate: item['releaseDate'] ?? '',
    );
  }


  // Search Songs

  Future<List<Song>> searchSongs(String term) async {

    List<Song> songs = [];

    http.Response response = await http.get(
      Uri.parse(
        'https://itunes.apple.com/search?term=${Uri.encodeComponent(term)}&entity=song&limit=25',
      ),
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      for (var item in data['results']) {
        songs.add(createSong(item));
      }

    } else {
      print(response.statusCode);
    }

    return songs;
  }


  // Search Albums

  Future<List<Album>> searchAlbums(String term) async {

    List<Album> albums = [];

    http.Response response = await http.get(
      Uri.parse(
        'https://itunes.apple.com/search?term=${Uri.encodeComponent(term)}&entity=album&limit=25',
      ),
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      for (var item in data['results']) {
        albums.add(createAlbum(item));
      }

    } else {
      print(response.statusCode);
    }

    return albums;
  }


  // Get Album Tracks

  Future<List<Song>> getAlbumTracks(int albumId) async {

    List<Song> songs = [];

    http.Response response = await http.get(
      Uri.parse(
        'https://itunes.apple.com/lookup?id=$albumId&entity=song',
      ),
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      for (var item in data['results']) {

        if (item['wrapperType'] == 'track') {
          songs.add(createSong(item));
        }
      }

    } else {
      print(response.statusCode);
    }

    return songs;
  }


  // Trending Songs

  Future<List<Song>> getTrendingSongs() async {

    List<Song> songs = [];

    http.Response response = await http.get(
      Uri.parse(
        'https://rss.applemarketingtools.com/api/v2/us/music/most-played/25/songs.json',
      ),
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      String ids = '';

      for (var item in data['feed']['results']) {

        if (ids == '') {
          ids = item['id'];
        } else {
          ids = '$ids,${item['id']}';
        }
      }

      if (ids != '') {

        http.Response detailsResponse = await http.get(
          Uri.parse(
            'https://itunes.apple.com/lookup?id=$ids&country=us',
          ),
        );

        if (detailsResponse.statusCode == 200) {

          final details = jsonDecode(
            detailsResponse.body,
          );

          for (var item in details['results']) {

            if (item['wrapperType'] == 'track') {
              songs.add(createSong(item));
            }
          }
        }
      }
    }

    return songs;
  }


  // Trending Albums

  Future<List<Album>> getTrendingAlbums() async {

    List<Album> albums = [];

    http.Response response = await http.get(
      Uri.parse(
        'https://rss.applemarketingtools.com/api/v2/us/music/most-played/25/albums.json',
      ),
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      String ids = '';

      for (var item in data['feed']['results']) {

        if (ids == '') {
          ids = item['id'];
        } else {
          ids = '$ids,${item['id']}';
        }
      }

      if (ids != '') {

        http.Response detailsResponse = await http.get(
          Uri.parse(
            'https://itunes.apple.com/lookup?id=$ids&country=us',
          ),
        );

        if (detailsResponse.statusCode == 200) {

          final details = jsonDecode(
            detailsResponse.body,
          );

          for (var item in details['results']) {

            if (item['wrapperType'] == 'collection') {
              albums.add(createAlbum(item));
            }
          }
        }
      }
    }

    return albums;
  }
}