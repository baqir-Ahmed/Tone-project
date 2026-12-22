// Parent Class

class Music {
  final int id;
  final String name;
  final String artist;
  final String artwork;
  final String genre;
  final String releaseDate;

  Music({
    required this.id,
    required this.name,
    required this.artist,
    required this.artwork,
    this.genre = '',
    this.releaseDate = '',
  });
}


// Song Class

class Song extends Music {
  final String albumName;
  final int duration;

  Song({
    required int id,
    required String name,
    required String artist,
    required String artwork,
    required this.albumName,
    String genre = '',
    String releaseDate = '',
    this.duration = 0,
  }) : super(
          id: id,
          name: name,
          artist: artist,
          artwork: artwork,
          genre: genre,
          releaseDate: releaseDate,
        );
}


// Album Class

class Album extends Music {
  final int trackCount;

  Album({
    required int id,
    required String name,
    required String artist,
    required String artwork,
    required this.trackCount,
    String genre = '',
    String releaseDate = '',
  }) : super(
          id: id,
          name: name,
          artist: artist,
          artwork: artwork,
          genre: genre,
          releaseDate: releaseDate,
        );
}