import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/user.dart';
import '../database/db_helper.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;
  final User user;

  const MovieDetailScreen({super.key, required this.movie, required this.user});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  bool _isInWatchlist = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkWatchlist();
  }

  Future<void> _checkWatchlist() async {
    final inList = await DBHelper.instance.isInWatchlist(
      widget.movie.tmdbId,
      widget.user.id,
    );
    setState(() {
      _isInWatchlist = inList;
      _isLoading = false;
    });
  }

  Future<void> _toggleWatchlist() async {
    if (_isInWatchlist) {
      await DBHelper.instance.deleteMovieByTmdbId(
        widget.movie.tmdbId,
        widget.user.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Retiré de la watchlist'),
            backgroundColor: Colors.grey.shade800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } else {
      await DBHelper.instance.insertMovie(widget.movie, widget.user.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ajouté à la watchlist !'),
            backgroundColor: const Color(0xFFE21221),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }

    setState(() => _isInWatchlist = !_isInWatchlist);
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFF0A0E21),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  movie.fullBackdropUrl.isNotEmpty
                      ? Image.network(
                    movie.fullBackdropUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF1C1E2D),
                    ),
                  )
                      : Container(color: const Color(0xFF1C1E2D)),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF0A0E21).withOpacity(0.8),
                          const Color(0xFF0A0E21),
                        ],
                        stops: const [0.3, 0.7, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster avec Hero animation
                      Hero(
                        tag: 'poster_${movie.tmdbId}',
                        child: Container(
                          width: 120,
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: movie.fullPosterUrl.isNotEmpty
                                ? Image.network(
                              movie.fullPosterUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFF1C1E2D),
                                child: const Icon(Icons.movie, color: Colors.grey, size: 40),
                              ),
                            )
                                : Container(
                              color: const Color(0xFF1C1E2D),
                              child: const Icon(Icons.movie, color: Colors.grey, size: 40),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, color: Colors.grey, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  movie.releaseDate.length >= 4
                                      ? movie.releaseDate.substring(0, 4)
                                      : 'Inconnue',
                                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  '${movie.voteAverage.toStringAsFixed(1)} / 10',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _isLoading
                                ? const SizedBox(
                              height: 44,
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                                : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _toggleWatchlist,
                                icon: Icon(
                                  _isInWatchlist ? Icons.bookmark : Icons.bookmark_outline,
                                  size: 20,
                                ),
                                label: Text(
                                  _isInWatchlist ? 'Dans la watchlist' : 'Ajouter à la watchlist',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isInWatchlist
                                      ? Colors.grey.shade800
                                      : const Color(0xFFE21221),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Synopsis',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview.isNotEmpty
                        ? movie.overview
                        : 'Aucun synopsis disponible.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}