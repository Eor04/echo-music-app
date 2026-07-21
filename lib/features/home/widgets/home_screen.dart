import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/glitch_text.dart';
import '../../../shared/widgets/cyberpunk_search_bar.dart';
import '../../../shared/widgets/neon_list_tile.dart';
import '../../../shared/widgets/cyberpunk_spinner.dart';
import '../../library/providers/library_provider.dart';
import '../../player/providers/player_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Header con logo
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00FFFF).withValues(alpha: 0.15),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.headphones,
                      color: Color(0xFF00FFFF),
                      size: 24,
                      shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 10)],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const GlitchText(
                    text: 'ECHO MUSIC',
                    style: TextStyle(
                      color: Color(0xFF00FFFF),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4.0,
                      shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 10)],
                    ),
                    glitchInterval: Duration(seconds: 6),
                  ),
                ],
              ),
            ),
          ),

          // Barra de búsqueda
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: CyberpunkSearchBar(
                controller: _searchController,
                onSubmitted: (query) => _performSearch(query),
                placeholderText: 'Buscar canciones, artistas, álbumes...',
              ),
            ),
          ),

          // Loading indicator
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CyberpunkSpinner(size: 48)),
              ),
            ),

          // Sección: Historial Reciente
          _buildSectionHeader('HISTORIAL RECIENTE', Icons.history),
          _buildHistorySection(),

          // Sección: Tus Favoritos
          _buildSectionHeader('TUS FAVORITOS', Icons.favorite),
          _buildFavoritesSection(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF00FFFF), size: 18,
              shadows: const [Shadow(color: Color(0xFF00FFFF), blurRadius: 6)]),
            const SizedBox(width: 8),
            GlitchText(
              text: title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
              glitchInterval: const Duration(seconds: 8),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 0.5,
                color: const Color(0xFF00FFFF).withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    final historyAsync = ref.watch(historyProvider);

    return historyAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CyberpunkSpinner(size: 36)),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: Center(child: Text('Error', style: TextStyle(color: Colors.red))),
      ),
      data: (songs) {
        if (songs.isEmpty) {
          return SliverToBoxAdapter(
            child: _buildEmptyState(
              icon: Icons.play_circle_outline,
              text: 'Busca una canción para empezar a escuchar',
            ),
          );
        }

        // Scroll horizontal de tarjetas
        return SliverToBoxAdapter(
          child: SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: songs.length > 10 ? 10 : songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                return _buildSongCard(song);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavoritesSection() {
    final likedAsync = ref.watch(likedSongsProvider);

    return likedAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CyberpunkSpinner(size: 36)),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: Center(child: Text('Error', style: TextStyle(color: Colors.red))),
      ),
      data: (songs) {
        if (songs.isEmpty) {
          return SliverToBoxAdapter(
            child: _buildEmptyState(
              icon: Icons.favorite_border,
              text: 'Dale like a canciones para verlas aquí',
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index >= songs.length) return null;
              final song = songs[index];
              return NeonListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    song.artUrl,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 48, height: 48,
                      color: Colors.grey[900],
                      child: const Icon(Icons.music_note, color: Color(0xFF00FFFF), size: 20),
                    ),
                  ),
                ),
                title: song.title,
                subtitle: song.artist,
                trailing: const Icon(Icons.play_arrow, color: Color(0xFF00FFFF), size: 20),
                onTap: () => _playSong(song),
              );
            },
            childCount: songs.length > 5 ? 5 : songs.length,
          ),
        );
      },
    );
  }

  Widget _buildSongCard(dynamic song) {
    return GestureDetector(
      onTap: () => _playSong(song),
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF00FFFF).withValues(alpha: 0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00FFFF).withValues(alpha: 0.08),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.network(
                  song.artUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[900],
                    child: const Icon(Icons.music_note, color: Color(0xFF00FFFF)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              song.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              song.artist,
              style: TextStyle(
                color: const Color(0xFF00FFFF).withValues(alpha: 0.6),
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icon, size: 48, color: const Color(0xFF00FFFF).withValues(alpha: 0.3)),
          const SizedBox(height: 12),
          Text(
            text,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _playSong(dynamic song) {
    final video = Video(
      VideoId(song.videoId),
      song.title,
      song.artist,
      ChannelId('UC_x5XG1OV2P6uZZ5FSM9Ttw'),
      null, '', null, '',
      Duration(milliseconds: song.durationMs),
      ThumbnailSet(song.videoId),
      const [],
      Engagement(1000, 0, 0),
      false,
    );
    ref.read(playerControllerProvider.notifier).playVideo(video);
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final ytService = ref.read(youtubeServiceProvider);
      final videos = await ytService.searchVideos(query);
      if (videos.isNotEmpty) {
        final controller = ref.read(playerControllerProvider.notifier);
        await controller.playVideo(videos.first);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se encontraron resultados.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
