import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/user.dart';
import '../database/db_helper.dart';
import 'movie_detail_screen.dart';
import 'edit_movie_screen.dart';

class WatchlistScreen extends StatefulWidget {
  final User user;

  const WatchlistScreen({super.key, required this.user});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<Movie> _watchlist = [];
  bool _isLoading = true;

  // Filtres et tri
  String _currentFilter = 'all'; // all, watched, unwatched
  String _currentSort = 'id DESC'; // id DESC, personal_rating DESC, title ASC
  String _currentSortLabel = 'Récent';

  // Stats
  int _totalCount = 0;
  int _watchedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    bool? isWatched;
    if (_currentFilter == 'watched') isWatched = true;
    if (_currentFilter == 'unwatched') isWatched = false;

    final movies = await DBHelper.instance.getFilteredWatchlist(
      widget.user.id,
      isWatched: isWatched,
      sortBy: _currentSort,
    );

    final total = await DBHelper.instance.getWatchlistCount(widget.user.id);
    final watched = await DBHelper.instance.getWatchedCount(widget.user.id);

    setState(() {
      _watchlist = movies;
      _totalCount = total;
      _watchedCount = watched;
      _isLoading = false;
    });
  }

  Future<void> _deleteMovie(Movie movie) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1E2D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer ce film ?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Voulez-vous retirer "${movie.title}" de votre watchlist ?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: Color(0xFFE21221))),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.deleteMovie(movie.localId!);
      _loadWatchlist();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${movie.title}" supprimé'),
            backgroundColor: Colors.grey.shade800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _openDetail(Movie movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie, user: widget.user)),
    );
    _loadWatchlist();
  }

  void _openEdit(Movie movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditMovieScreen(movie: movie)),
    );
    _loadWatchlist();
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1E2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trier par',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSortOption('Plus récent', 'id DESC'),
            _buildSortOption('Plus ancien', 'id ASC'),
            _buildSortOption('Meilleure note perso', 'personal_rating DESC'),
            _buildSortOption('Note TMDb', 'vote_average DESC'),
            _buildSortOption('Titre A → Z', 'title ASC'),
            _buildSortOption('Titre Z → A', 'title DESC'),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String sortValue) {
    final isSelected = _currentSort == sortValue;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFFE21221) : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFFE21221))
          : null,
      onTap: () {
        setState(() {
          _currentSort = sortValue;
          _currentSortLabel = label;
        });
        Navigator.pop(context);
        _loadWatchlist();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                'Ma Watchlist',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Compteurs stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildStatCard('Total', _totalCount, const Color(0xFFE21221)),
                  const SizedBox(width: 10),
                  _buildStatCard('Vus', _watchedCount, Colors.green),
                  const SizedBox(width: 10),
                  _buildStatCard('À voir', _totalCount - _watchedCount, Colors.amber),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Filtres
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildFilterChip('Tous', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Vus', 'watched'),
                  const SizedBox(width: 8),
                  _buildFilterChip('À voir', 'unwatched'),
                  const Spacer(),
                  // Bouton tri
                  GestureDetector(
                    onTap: _showSortOptions,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1E2D),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sort, color: Colors.grey, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            _currentSortLabel,
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Liste
            Expanded(
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFE21221)),
              )
                  : _watchlist.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_outline, size: 80, color: Colors.grey.shade800),
                    const SizedBox(height: 16),
                    Text(
                      _currentFilter == 'all'
                          ? 'Votre watchlist est vide'
                          : 'Aucun film dans cette catégorie',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ajoutez des films depuis l\'onglet Découvrir',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _watchlist.length,
                itemBuilder: (context, index) {
                  return _buildWatchlistItem(_watchlist[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: color.withOpacity(0.7), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String filterValue) {
    final isSelected = _currentFilter == filterValue;
    return GestureDetector(
      onTap: () {
        setState(() => _currentFilter = filterValue);
        _loadWatchlist();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE21221) : const Color(0xFF1C1E2D),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildWatchlistItem(Movie movie) {
    return GestureDetector(
      onTap: () => _openDetail(movie),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1E2D),
          borderRadius: BorderRadius.circular(16),
          border: movie.isWatched
              ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
              : null,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 75,
                height: 110,
                child: movie.fullPosterUrl.isNotEmpty
                    ? Image.network(
                  movie.fullPosterUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFF2A2D3E),
                    child: const Icon(Icons.movie, color: Colors.grey),
                  ),
                )
                    : Container(
                  color: const Color(0xFF2A2D3E),
                  child: const Icon(Icons.movie, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          movie.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (movie.isWatched)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Vu',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white60, fontSize: 13),
                      ),
                      if (movie.personalRating > 0) ...[
                        const SizedBox(width: 12),
                        const Icon(Icons.person, color: Color(0xFFE21221), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${movie.personalRating.toStringAsFixed(1)}/10',
                          style: const TextStyle(
                            color: Color(0xFFE21221),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (movie.personalNote.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      movie.personalNote,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildActionButton(
                        icon: Icons.edit,
                        label: 'Modifier',
                        color: const Color(0xFF4A9DFF),
                        onTap: () => _openEdit(movie),
                      ),
                      const SizedBox(width: 10),
                      _buildActionButton(
                        icon: Icons.delete_outline,
                        label: 'Supprimer',
                        color: const Color(0xFFE21221),
                        onTap: () => _deleteMovie(movie),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}