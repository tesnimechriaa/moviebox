import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'movie_detail_screen.dart';

class FullListScreen extends StatefulWidget {
  final String title;
  final String category;
  final User user;

  const FullListScreen({
    super.key,
    required this.title,
    required this.category,
    required this.user,
  });

  @override
  State<FullListScreen> createState() => _FullListScreenState();
}

class _FullListScreenState extends State<FullListScreen> {
  List<Movie> _movies = [];
  int _currentPage = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMovies();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMovies() async {
    try {
      final movies = await _fetchByCategory(1);
      setState(() {
        _movies = movies;
        _isLoading = false;
        _hasMore = movies.length >= 20;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() => _isLoadingMore = true);
    _currentPage++;

    try {
      final newMovies = await _fetchByCategory(_currentPage);
      setState(() {
        _movies.addAll(newMovies);
        _isLoadingMore = false;
        _hasMore = newMovies.length >= 20;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
        _currentPage--;
      });
    }
  }

  Future<List<Movie>> _fetchByCategory(int page) async {
    switch (widget.category) {
      case 'popular':
        return ApiService.getPopularMovies(page: page);
      case 'top_rated':
        return ApiService.getTopRatedMovies(page: page);
      case 'now_playing':
        return ApiService.getNowPlayingMovies(page: page);
      default:
        return ApiService.getPopularMovies(page: page);
    }
  }

  void _openDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovieDetailScreen(movie: movie, user: widget.user),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0A0E21),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(color: Color(0xFFE21221)),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_movies.length} films chargés',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
                const Spacer(),
                Text(
                  'Page $_currentPage',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.55,
                crossAxisSpacing: 10,
                mainAxisSpacing: 14,
              ),
              itemCount: _movies.length + (_isLoadingMore ? 3 : 0),
              itemBuilder: (context, index) {
                if (index >= _movies.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        color: Color(0xFFE21221),
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }
                final movie = _movies[index];
                return _buildGridItem(movie);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(Movie movie) {
    return GestureDetector(
      onTap: () => _openDetail(movie),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Hero(
              tag: 'poster_${movie.tmdbId}',
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF1C1E2D),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: movie.fullPosterUrl.isNotEmpty
                      ? Image.network(
                    movie.fullPosterUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.movie, color: Colors.grey),
                    ),
                  )
                      : const Center(
                    child: Icon(Icons.movie, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            movie.title,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 11),
              const SizedBox(width: 3),
              Text(
                movie.voteAverage.toStringAsFixed(1),
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}