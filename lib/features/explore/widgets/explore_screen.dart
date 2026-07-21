import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/glitch_text.dart';
import '../../../shared/widgets/cyberpunk_spinner.dart';
import '../../player/providers/player_provider.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  bool _isSearching = false;

  final List<_Genre> _genres = [
    _Genre('Pop', Icons.music_note, [const Color(0xFF00FFFF), const Color(0xFF0066CC)]),
    _Genre('Hip-Hop', Icons.mic, [const Color(0xFF00FFFF), const Color(0xFF6600CC)]),
    _Genre('Rock', Icons.electric_bolt, [const Color(0xFF00FFFF), const Color(0xFFCC3300)]),
    _Genre('Electrónica', Icons.waves, [const Color(0xFF00FFFF), const Color(0xFF00CC66)]),
    _Genre('Reggaetón', Icons.nightlife, [const Color(0xFF00FFFF), const Color(0xFFCC6600)]),
    _Genre('R&B', Icons.favorite, [const Color(0xFF00FFFF), const Color(0xFFCC0066)]),
    _Genre('Jazz', Icons.piano, [const Color(0xFF00FFFF), const Color(0xFF996633)]),
    _Genre('Clásica', Icons.library_music, [const Color(0xFF00FFFF), const Color(0xFF336699)]),
    _Genre('Latina', Icons.celebration, [const Color(0xFF00FFFF), const Color(0xFFCC3366)]),
    _Genre('Indie', Icons.headphones, [const Color(0xFF00FFFF), const Color(0xFF339966)]),
    _Genre('K-Pop', Icons.star, [const Color(0xFF00FFFF), const Color(0xFFCC33CC)]),
    _Genre('Lo-Fi', Icons.cloud, [const Color(0xFF00FFFF), const Color(0xFF336699)]),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 8),
              child: Row(
                children: [
                  const Icon(Icons.explore, color: Color(0xFF00FFFF), size: 22,
                    shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 8)]),
                  const SizedBox(width: 10),
                  const GlitchText(
                    text: 'EXPLORAR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3.0,
                    ),
                    glitchInterval: Duration(seconds: 7),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 0.5,
                      color: const Color(0xFF00FFFF).withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),

            if (_isSearching)
              const Expanded(
                child: Center(child: CyberpunkSpinner(size: 48)),
              )
            else
              // Grid de géneros
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: _genres.length,
                  itemBuilder: (context, index) {
                    return _buildGenreCard(_genres[index]);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreCard(_Genre genre) {
    return GestureDetector(
      onTap: () => _searchGenre(genre.name),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              genre.colors[0].withValues(alpha: 0.08),
              genre.colors[1].withValues(alpha: 0.15),
            ],
          ),
          border: Border.all(
            color: genre.colors[0].withValues(alpha: 0.25),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: genre.colors[0].withValues(alpha: 0.08),
              blurRadius: 8,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              genre.icon,
              color: const Color(0xFF00FFFF),
              size: 32,
              shadows: const [Shadow(color: Color(0xFF00FFFF), blurRadius: 8)],
            ),
            const SizedBox(height: 10),
            Text(
              genre.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchGenre(String genre) async {
    setState(() => _isSearching = true);
    try {
      final ytService = ref.read(youtubeServiceProvider);
      final videos = await ytService.searchVideos('$genre music mix 2024');
      if (videos.isNotEmpty) {
        final controller = ref.read(playerControllerProvider.notifier);
        await controller.playVideo(videos.first);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }
}

class _Genre {
  final String name;
  final IconData icon;
  final List<Color> colors;

  const _Genre(this.name, this.icon, this.colors);
}
