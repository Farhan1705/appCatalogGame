import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/game.dart';
import '../widgets/game_card.dart';
import '../widgets/loading_widget.dart';
import 'all_games_page.dart';

const _bg = Color(0xFF0F2027);
const _accent = Color(0xFF4FC3F7);

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  List<Game> _favoriteGames = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final User? user = _authService.getCurrentUser();
    if (user == null) { setState(() => _isLoading = false); return; }
    final profile = await _authService.getUserProfile(user.uid);
    final List<int> ids = List<int>.from(profile?['favoriteGames'] ?? []);
    final List<Game> games = [];
    for (int id in ids) {
      try { games.add(await _apiService.getGameById(id)); } catch (_) {}
    }
    setState(() { _favoriteGames = games; _isLoading = false; });
  }

  Future<void> _removeFavorite(int gameId) async {
    final User? user = _authService.getCurrentUser();
    if (user == null) return;
    await _authService.removeFromFavorites(user.uid, gameId);
    setState(() => _favoriteGames.removeWhere((g) => g.id == gameId));
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.getCurrentUser();
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: const Text('Favorites', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
        actions: [
          if (!_isLoading && _favoriteGames.isNotEmpty)
            IconButton(icon: const Icon(Icons.refresh, color: _accent), onPressed: _loadFavorites),
        ],
      ),
      body: user == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 64, color: Colors.white24),
                  const SizedBox(height: 16),
                  const Text('Silakan login terlebih dahulu', style: TextStyle(color: Colors.white38)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    style: ElevatedButton.styleFrom(backgroundColor: _accent, foregroundColor: _bg),
                    child: const Text('Login'),
                  ),
                ],
              ),
            )
          : _isLoading
              ? const LoadingWidget()
              : _favoriteGames.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite_border, size: 64, color: Colors.white.withOpacity(0.15)),
                          const SizedBox(height: 16),
                          const Text('Belum ada game favorit', style: TextStyle(color: Colors.white38, fontSize: 16)),
                          const SizedBox(height: 8),
                          Text('Tambahkan dari halaman Games', style: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13)),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.68,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _favoriteGames.length,
                      itemBuilder: (context, index) {
                        final game = _favoriteGames[index];
                        return Stack(
                          children: [
                            GameCard(
                              game: game,
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailPage(game: game))),
                            ),
                            Positioned(
                              top: 8, right: 8,
                              child: GestureDetector(
                                onTap: () => _removeFavorite(game.id),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
    );
  }
}
