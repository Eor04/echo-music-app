import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/library_provider.dart';
import '../../../core/models/song_model.dart';
import '../../player/providers/player_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../../../shared/widgets/neon_list_tile.dart';
import '../../../shared/widgets/cyberpunk_spinner.dart';
import '../../../shared/widgets/glitch_text.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Row(
            children: [
              Icon(Icons.collections, color: Color(0xFF00FFFF), size: 22,
                  shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 8)]),
              SizedBox(width: 10),
              GlitchText(
                text: 'BIBLIOTECA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3.0,
                ),
                glitchInterval: Duration(seconds: 7),
              ),
            ],
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: const Color(0xFF00FFFF),
            indicatorWeight: 3,
            labelColor: const Color(0xFF00FFFF),
            unselectedLabelColor: Colors.white54,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
            tabs: const [
              Tab(text: 'HISTORIAL'),
              Tab(text: 'ME GUSTA'),
              Tab(text: 'DESCARGAS'),
              Tab(text: 'PLAYLISTS'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(context, ref, historyProvider, 'No has escuchado nada aún.'),
            _buildList(context, ref, likedSongsProvider, 'No tienes canciones favoritas.'),
            _buildList(context, ref, downloadsProvider, 'No tienes música descargada.'),
            _buildPlaylists(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, ProviderBase<AsyncValue<List<SongModel>>> provider, String emptyMsg) {
    final asyncData = ref.watch(provider);
    final mediaItem = ref.watch(mediaItemProvider).value;
    
    return asyncData.when(
      loading: () => const Center(child: CyberpunkSpinner(size: 48)),
      error: (e, st) => const Center(child: Text('Error al cargar', style: TextStyle(color: Colors.red))),
      data: (songs) {
        if (songs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.library_music, size: 64, color: const Color(0xFF00FFFF).withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text(emptyMsg, style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 16, bottom: 80, left: 8, right: 8),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            final isActive = song.videoId == mediaItem?.id;
            
            return NeonListTile(
              isActive: isActive,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(song.artUrl, width: 48, height: 48, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 48, height: 48, color: Colors.grey[900],
                    child: const Icon(Icons.music_note, color: Color(0xFF00FFFF), size: 20),
                  ),
                ),
              ),
              title: song.title,
              subtitle: song.artist,
              trailing: isActive 
                  ? const Icon(Icons.volume_up, color: Color(0xFF00FFFF), size: 20, shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 6)])
                  : const Icon(Icons.play_arrow, color: Colors.white54, size: 20),
              onTap: () {
                final video = Video(
                  VideoId(song.videoId),
                  song.title,
                  song.artist,
                  ChannelId('UC_x5XG1OV2P6uZZ5FSM9Ttw'),
                  null,
                  '',
                  null,
                  '',
                  Duration(milliseconds: song.durationMs),
                  ThumbnailSet(song.videoId),
                  const [],
                  Engagement(1000, 0, 0),
                  false,
                );
                ref.read(playerControllerProvider.notifier).playVideo(video);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPlaylists(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(playlistsProvider);
    
    return asyncData.when(
      loading: () => const Center(child: CyberpunkSpinner(size: 48)),
      error: (e, st) => const Center(child: Text('Error al cargar', style: TextStyle(color: Colors.red))),
      data: (playlists) {
        if (playlists.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.queue_music, size: 64, color: const Color(0xFF00FFFF).withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text('No tienes Playlists.', style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 16, bottom: 80, left: 8, right: 8),
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final playlist = playlists[index];
            return NeonListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF00FFFF).withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.queue_music, color: Color(0xFF00FFFF)),
              ),
              title: playlist.name,
              subtitle: '${playlist.songs.length} canciones',
              trailing: const Icon(Icons.chevron_right, color: Colors.white54),
            );
          },
        );
      }
    );
  }
}
