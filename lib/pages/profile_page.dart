import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

const _bg = Color(0xFF0F2027);
const _card = Color(0xFF1A2E3B);
const _accent = Color(0xFF4FC3F7);
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  User? _currentUser;
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    _currentUser = _authService.getCurrentUser();
    if (_currentUser != null) {
      _userProfile = await _authService.getUserProfile(_currentUser!.uid);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return '-';
    try {
      final dt = timestamp.toDate();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _accent, strokeWidth: 2))
          : _currentUser == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_off, size: 64, color: Colors.white24),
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
              : Container(
                  color: _bg,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile header
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(colors: [_accent, Color(0xFF7C4DFF)]),
                                boxShadow: [BoxShadow(color: _accent.withOpacity(0.3), blurRadius: 20)],
                              ),
                              child: Center(
                                child: Text(
                                  (_currentUser!.displayName?.isNotEmpty == true ? _currentUser!.displayName! : _currentUser!.email!).substring(0, 1).toUpperCase(),
                                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _currentUser!.displayName ?? _currentUser!.email!.split('@')[0],
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(_currentUser!.email!, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Statistik
                      const Text('Statistik', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _StatCard(icon: Icons.favorite, color: Colors.redAccent, label: 'Favorit', value: '${(_userProfile?["favoriteGames"] as List?)?.length ?? 0}'),
                          const SizedBox(width: 10),
                          _StatCard(icon: Icons.calendar_today, color: _accent, label: 'Bergabung', value: _formatDate(_userProfile?['createdAt'])),
                          const SizedBox(width: 10),
                          _StatCard(
                            icon: Icons.verified_user,
                            color: _currentUser!.emailVerified ? Colors.greenAccent : Colors.orangeAccent,
                            label: 'Status',
                            value: _currentUser!.emailVerified ? 'Verified' : 'Unverified',
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Informasi Akun
                      const Text('Informasi Akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
                      const SizedBox(height: 12),
                      _InfoTile(icon: Icons.person_outline, label: 'Nama', value: _currentUser!.displayName ?? '-'),
                      _InfoTile(icon: Icons.email_outlined, label: 'Email', value: _currentUser!.email ?? '-'),
                      _InfoTile(
                        icon: Icons.access_time,
                        label: 'Terakhir Login',
                        value: _currentUser!.metadata.lastSignInTime != null
                            ? '${_currentUser!.metadata.lastSignInTime!.day}/${_currentUser!.metadata.lastSignInTime!.month}/${_currentUser!.metadata.lastSignInTime!.year}'
                            : '-',
                      ),
                      _InfoTile(
                        icon: Icons.app_registration,
                        label: 'Terdaftar Sejak',
                        value: _currentUser!.metadata.creationTime != null
                            ? '${_currentUser!.metadata.creationTime!.day}/${_currentUser!.metadata.creationTime!.month}/${_currentUser!.metadata.creationTime!.year}'
                            : '-',
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Logout'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent, width: 1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.4)), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: _accent, size: 18),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}