import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/library_provider.dart';
import '../../../core/models/song_model.dart';
import '../../player/providers/player_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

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
          title: const Text('Biblioteca', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.cyanAccent,
            labelColor: Colors.cyanAccent,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'Historial'),
              Tab(text: 'Me gusta'),
              Tab(text: 'Descargas'),
              Tab(text: 'Playlists'),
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

  Widget _buildList(BuildContext context, WidgetRef ref, AlwaysAliveProviderBase<AsyncValue<List<SongModel>>> provider, String emptyMsg) {
    final asyncData = ref.watch(provider);
    
    return asyncData.when(
      loading: () => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      error: (e, st) => const Center(child: Text('Error al cargar', style: TextStyle(color: Colors.red))),
      data: (songs) {
        if (songs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.music_note, size: 64, color: Colors.white24),
                const SizedBox(height: 16),
                Text(emptyMsg, style: const TextStyle(color: Colors.white54)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80), // padding para MiniPlayer
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(song.artUrl, width: 48, height: 48, fit: BoxFit.cover),
              ),
              title: Text(song.title, style: const TextStyle(color: Colors.white), maxLines: 1),
              subtitle: Text(song.artist, style: const TextStyle(color: Colors.white54), maxLines: 1),
              trailing: const Icon(Icons.more_vert, color: Colors.white54),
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
      loading: () => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      error: (e, st) => const Center(child: Text('Error al cargar', style: TextStyle(color: Colors.red))),
      data: (playlists) {
        if (playlists.isEmpty) {
          return const Center(
            child: Text('No tienes Playlists.', style: TextStyle(color: Colors.white54)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final playlist = playlists[index];
            return ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.queue_music, color: Colors.cyanAccent),
              ),
              title: Text(playlist.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text('${playlist.songs.length} canciones', style: const TextStyle(color: Colors.white54)),
            );
          },
        );
      }
    );
  }
}
