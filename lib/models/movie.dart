class Movie {
  int? localId;
  final int tmdbId;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String releaseDate;
  bool isWatched;
  double personalRating;
  String personalNote;

  Movie({
    this.localId,
    required this.tmdbId,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    this.isWatched = false,
    this.personalRating = 0.0,
    this.personalNote = '',
  });

  // Depuis l'API TMDb
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      tmdbId: json['id'] ?? 0,
      title: json['title'] ?? 'Sans titre',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
    );
  }

  // Depuis SQLite
  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      localId: map['id'],
      tmdbId: map['tmdb_id'],
      title: map['title'],
      overview: map['overview'],
      posterPath: map['poster_path'],
      backdropPath: map['backdrop_path'],
      voteAverage: map['vote_average'],
      releaseDate: map['release_date'],
      isWatched: map['is_watched'] == 1,
      personalRating: map['personal_rating'] ?? 0.0,
      personalNote: map['personal_note'] ?? '',
    );
  }

  // Vers SQLite
  Map<String, dynamic> toMap() {
    return {
      'tmdb_id': tmdbId,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'vote_average': voteAverage,
      'release_date': releaseDate,
      'is_watched': isWatched ? 1 : 0,
      'personal_rating': personalRating,
      'personal_note': personalNote,
    };
  }

  // URL complète de l'image poster
  String get fullPosterUrl {
    if (posterPath.isEmpty) return '';
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  // URL complète du backdrop
  String get fullBackdropUrl {
    if (backdropPath.isEmpty) return '';
    return 'https://image.tmdb.org/t/p/w780$backdropPath';
  }
}