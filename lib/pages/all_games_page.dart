import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/game.dart';
import '../widgets/game_card.dart';
import '../widgets/filter_chips.dart';
import '../widgets/loading_widget.dart';

const _bg = Color(0xFF0F2027);
const _card = Color(0xFF1A2E3B);
const _accent = Color(0xFF4FC3F7);

class AllGamesPage extends StatefulWidget {
  const AllGamesPage({super.key});

  @override
  State<AllGamesPage> createState() => _AllGamesPageState();
}

class _AllGamesPageState extends State<AllGamesPage> {
  bool _isGrid = true; // true = grid view, false = list view
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List<Game> _games = [];
  List<Game> _filteredGames = [];
  bool _isLoading = true;
  bool _isSearching = false;
  String _error = '';
  String _selectedPlatform = 'all';
  String _selectedCategory = 'all';
  String _selectedSortBy = 'relevance';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    setState(() { _isLoading = true; _error = ''; });
    try {
      final games = await _apiService.getGames(
        platform: _selectedPlatform == 'all' ? null : _selectedPlatform,
        category: _selectedCategory == 'all' ? null : _selectedCategory,
        sortBy: _selectedSortBy == 'relevance' ? null : _selectedSortBy,
      );
      setState(() {
        _games = games;
        _filteredGames = games;
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  void _onSearch(String query) {
    setState(() {
      _filteredGames = query.isEmpty
          ? _games
          : _games.where((g) => g.title.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onSearch,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cari game...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  border: InputBorder.none,
                ),
              )
            : const Text('ZeroCost', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: _accent),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _filteredGames = _games;
                }
              });
            },
          ),
          if (!_isSearching) ...[ // existing actions
            IconButton(
              icon: const Icon(Icons.refresh, color: _accent),
              onPressed: _loadGames,
            ),
            IconButton(
              icon: Icon(_isGrid ? Icons.grid_view : Icons.list, color: _accent),
              onPressed: () {
                setState(() => _isGrid = !_isGrid);
              },
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          Container(
            color: _card,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilterChips(
              selectedPlatform: _selectedPlatform,
              selectedCategory: _selectedCategory,
              selectedSortBy: _selectedSortBy,
              onPlatformChanged: (v) { setState(() => _selectedPlatform = v); _loadGames(); },
              onCategoryChanged: (v) { setState(() => _selectedCategory = v); _loadGames(); },
              onSortByChanged: (v) { setState(() => _selectedSortBy = v); _loadGames(); },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _error.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wifi_off, color: Colors.white24, size: 60),
                            const SizedBox(height: 16),
                            Text(_error, style: const TextStyle(color: Colors.white38), textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadGames,
                              style: ElevatedButton.styleFrom(backgroundColor: _accent, foregroundColor: _bg),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    : _filteredGames.isEmpty
                        ? const Center(child: Text('Tidak ada game ditemukan', style: TextStyle(color: Colors.white38)))
                        : _isGrid
                            ? GridView.builder(
                                padding: const EdgeInsets.all(12),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.68,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: _filteredGames.length,
                                itemBuilder: (context, index) => GameCard(
                                  game: _filteredGames[index],
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailPage(game: _filteredGames[index]))),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                itemCount: _filteredGames.length,
                                itemBuilder: (context, index) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: GameCard(
                                    game: _filteredGames[index],
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailPage(game: _filteredGames[index]))),
                                  ),
                                ),
                              ),
          ),
        ],
      ),
    );
  }
}

class GameDetailPage extends StatefulWidget {
  final Game game;
  const GameDetailPage({super.key, required this.game});

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  bool _isFavorite = false;
  bool _isLoading = true;
  double _userRating = 0;
  final _reviewController = TextEditingController();
  bool _isSubmitting = false;
  Game? _fullGame;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _checkFavorite();
    _loadUserReview();
    _loadFullGameDetails();
  }

  Future<void> _loadFullGameDetails() async {
    try {
      final gameDetails = await _apiService.getGameById(widget.game.id);
      if (mounted) {
        setState(() {
          _fullGame = gameDetails;
        });
      }
    } catch (e) {
      // Ignore error, fallback to widget.game
    }
  }

  Future<void> _loadUserReview() async {
    final user = _authService.getCurrentUser();
    if (user == null) return;
    final data = await _authService.getUserReview(widget.game.id, user.uid);
    if (data != null && mounted) {
      setState(() {
        _userRating = (data['rating'] as num).toDouble();
        _reviewController.text = data['review'] ?? '';
      });
    }
  }

  Future<void> _checkFavorite() async {
    final user = _authService.getCurrentUser();
    if (user == null) { setState(() => _isLoading = false); return; }
    final profile = await _authService.getUserProfile(user.uid);
    final List<int> ids = List<int>.from(profile?['favoriteGames'] ?? []);
    setState(() { _isFavorite = ids.contains(widget.game.id); _isLoading = false; });
  }

  Future<void> _toggleFavorite() async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan login terlebih dahulu')));
      return;
    }
    if (_isFavorite) {
      await _authService.removeFromFavorites(user.uid, widget.game.id);
    } else {
      await _authService.addToFavorites(user.uid, widget.game.id);
    }
    setState(() => _isFavorite = !_isFavorite);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isFavorite ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit'),
        backgroundColor: _isFavorite ? Colors.green[700] : Colors.red[700],
        duration: const Duration(seconds: 1),
      ));
    }
  }

  Future<void> _submitReview() async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan login terlebih dahulu')));
      return;
    }
    if (_userRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih rating terlebih dahulu')));
      return;
    }
    setState(() => _isSubmitting = true);
    await _authService.submitReview(
      widget.game.id,
      user.uid,
      user.displayName ?? user.email!.split('@')[0],
      _userRating,
      _reviewController.text.trim(),
    );
    setState(() => _isSubmitting = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review berhasil disimpan'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: _bg,
            foregroundColor: Colors.white,
            actions: [
              _isLoading
                  ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: _accent, strokeWidth: 2)))
                  : IconButton(
                      icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: _isFavorite ? Colors.redAccent : Colors.white),
                      onPressed: _toggleFavorite,
                    ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: widget.game.thumbnail,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(color: _card, child: const Icon(Icons.broken_image, color: Colors.white24, size: 60)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.game.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Tag(label: widget.game.genre, color: _accent),
                      const SizedBox(width: 8),
                      _Tag(label: widget.game.platform, color: const Color(0xFF7C4DFF)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _Section(title: 'Deskripsi', content: widget.game.shortDescription),
                  _Section(title: 'Publisher', content: widget.game.publisher),
                  _Section(title: 'Developer', content: widget.game.developer),
                  _Section(title: 'Tanggal Rilis', content: widget.game.releaseDate),
                  const SizedBox(height: 8),

                  Builder(
                    builder: (context) {
                      final reqs = _fullGame?.minimumSystemRequirements ?? widget.game.minimumSystemRequirements;
                      if (reqs == null || reqs.isEmpty) return const SizedBox.shrink();
                      
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('System Requirements', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: _card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.05)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: reqs.entries.map((e) {
                                final key = e.key.replaceAll('_', ' ').toUpperCase();
                                final val = e.value?.toString().trim() ?? '-';
                                if (val.isEmpty || val == '?') return const SizedBox.shrink();
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 80,
                                        child: Text(
                                          key,
                                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          val,
                                          style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  // Rating & Review Section
                  const Text('Rating & Review', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
                  const SizedBox(height: 12),

                  // Star rating input
                  Row(
                    children: List.generate(5, (i) => GestureDetector(
                      onTap: () => setState(() => _userRating = i + 1.0),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                          i < _userRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 12),

                  // Review text input
                  TextField(
                    controller: _reviewController,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Tulis review kamu...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13),
                      filled: true,
                      fillColor: _card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _accent, width: 1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitReview,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: _bg,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Simpan Review', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reviews list
                  const Text('Semua Review', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
                  const SizedBox(height: 12),
                  StreamBuilder(
                    stream: _authService.getReviews(widget.game.id),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
                      final docs = snapshot.data!.docs;
                      if (docs.isEmpty) return Text('Belum ada review', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13));
                      return Column(
                        children: docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final rating = (data['rating'] as num).toDouble();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(data['userName'] ?? 'User', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                                    Row(
                                      children: List.generate(5, (i) => Icon(
                                        i < rating ? Icons.star : Icons.star_border,
                                        color: Colors.amber, size: 14,
                                      )),
                                    ),
                                  ],
                                ),
                                if ((data['review'] as String?)?.isNotEmpty == true) ...[
                                  const SizedBox(height: 6),
                                  Text(data['review'], style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String content;
  const _Section({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(content, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.75), height: 1.5)),
        ],
      ),
    );
  }
}
