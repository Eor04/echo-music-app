import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import '../../../core/services/database_service.dart';
import '../../../core/services/download_service.dart';
import 'lyrics_tab.dart';
import 'queue_tab.dart';
import '../../../main.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaItem = ref.watch(mediaItemProvider).value;
    final playbackState = ref.watch(playerStateProvider).value;
    final position = ref.watch(audioPositionProvider).value ?? Duration.zero;
    final controller = ref.read(playerControllerProvider.notifier);

    if (mediaItem == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A0A),
        body: Center(child: Text('No media', style: TextStyle(color: Colors.white))),
      );
    }

    final isPlaying = playbackState?.playing ?? false;
    final duration = mediaItem.duration ?? Duration.zero;

    return Scaffold(
      backgroundColor: const Color(0xFF050505), // Negro Ultra Premium
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.cyanAccent, size: 32),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'REPRODUCIENDO AHORA',
          style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 2.0, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.cyanAccent),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: const Color(0xFF111111),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => DraggableScrollableSheet(
                  initialChildSize: 0.6,
                  minChildSize: 0.4,
                  maxChildSize: 0.9,
                  expand: false,
                  builder: (_, scrollController) => SafeArea(
                    child: Column(
                      children: [
                        // Pequeña barra superior (Handle)
                        Container(
                          margin: const EdgeInsets.only(top: 12, bottom: 8),
                          height: 4,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.white30,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        // Encabezado con la canción actual
                        ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: mediaItem.artUri != null
                                ? Image.network(mediaItem.artUri.toString(), width: 48, height: 48, fit: BoxFit.cover)
                                : Container(width: 48, height: 48, color: Colors.grey[900]),
                          ),
                          title: Text(mediaItem.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1),
                          subtitle: Text(mediaItem.artist ?? 'Unknown', style: const TextStyle(color: Colors.cyanAccent), maxLines: 1),
                        ),
                        const Divider(color: Colors.white12),
                        // Lista de Opciones
                        Expanded(
                          child: ListView(
                            controller: scrollController,
                            children: [
                              _buildMenuItem(context, Icons.radio, 'Comenzar mix', () {}),
                              _buildMenuItem(context, Icons.playlist_play, 'Reproducir a continuación', () {
                                final currentQueue = audioHandler.queue.value;
                                final currentIndex = currentQueue.indexOf(mediaItem);
                                if (currentIndex != -1) {
                                  audioHandler.insertQueueItem(currentIndex + 1, mediaItem);
                                }
                              }),
                              _buildMenuItem(context, Icons.queue_music, 'Agregar a la fila', () {
                                audioHandler.addQueueItem(mediaItem);
                              }),
                              _buildMenuItem(context, Icons.library_add, 'Guardar en la biblioteca', () {
                                final db = ref.read(databaseServiceProvider);
                                db.toggleLike(mediaItem.id, mediaItem.title, mediaItem.artist ?? '', mediaItem.duration?.inMilliseconds ?? 0, mediaItem.artUri.toString());
                              }),
                              _buildMenuItem(context, Icons.download, 'Descargar', () {
                                final ytService = ref.read(youtubeServiceProvider);
                                ytService.getAudioStreamUrl(mediaItem.id).then((url) {
                                  if (url != null) {
                                    ref.read(downloadServiceProvider).downloadAudio(url, mediaItem.id, mediaItem.title);
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Descargando...'), backgroundColor: Colors.cyanAccent));
                                  }
                                });
                              }),
                              _buildMenuItem(context, Icons.playlist_add, 'Guardar en una playlist', () {
                                // Aquí se abriría un diálogo para seleccionar o crear una playlist
                                final db = ref.read(databaseServiceProvider);
                                db.createPlaylist('Mi Playlist Nueva').then((_) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Playlist Creada'), backgroundColor: Colors.cyanAccent));
                                });
                              }),
                              _buildMenuItem(context, Icons.remove_circle_outline, 'Quitar de la fila', () {
                                audioHandler.removeQueueItem(mediaItem);
                              }),
                              _buildMenuItem(context, Icons.album_outlined, 'Ir al álbum', () {}),
                              _buildMenuItem(context, Icons.person_outline, 'Ir al artista', () {}),
                              _buildMenuItem(context, Icons.people_outline, 'Ver créditos de la canción', () {}),
                              _buildMenuItem(context, Icons.share, 'Compartir', () {}),
                              _buildMenuItem(context, Icons.flag_outlined, 'Denunciar', () {}),
                              _buildMenuItem(context, Icons.push_pin_outlined, 'Fijar en Volver a escuchar', () {}),
                              ListTile(
                                leading: const Icon(Icons.delete_sweep, color: Colors.cyanAccent),
                                title: const Text('Descartar fila', style: TextStyle(color: Colors.white)),
                                onTap: () {
                                  controller.dismissQueue();
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop(); // Cierra el menú y el reproductor
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Portada Neón
          Expanded(
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyanAccent.withOpacity(0.6), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyanAccent.withOpacity(0.25),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: mediaItem.artUri != null
                        ? Image.network(mediaItem.artUri.toString(), fit: BoxFit.cover)
                        : Container(color: Colors.grey[900]),
                  ),
                ),
              ),
            ),
          ),
          
          // Información de la pista
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mediaItem.title,
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mediaItem.artist ?? 'Unknown',
                        style: const TextStyle(color: Colors.cyanAccent, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Consumer(
                  builder: (context, ref, child) {
                    final isLikedAsync = ref.watch(isLikedProvider(mediaItem.id));
                    final isLiked = isLikedAsync.value ?? false;
                    return IconButton(
                      icon: Icon(isLiked ? Icons.thumb_up : Icons.thumb_up_outlined, color: Colors.cyanAccent),
                      onPressed: () {
                        final db = ref.read(databaseServiceProvider);
                        db.toggleLike(
                          mediaItem.id,
                          mediaItem.title,
                          mediaItem.artist ?? 'Unknown',
                          mediaItem.duration?.inMilliseconds ?? 0,
                          mediaItem.artUri?.toString() ?? '',
                        );
                      },
                    );
                  }
                ),
                IconButton(icon: const Icon(Icons.thumb_down_outlined, color: Colors.white54), onPressed: () {}),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Barra de Progreso Neón
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: Colors.cyanAccent,
                    inactiveTrackColor: Colors.cyan.withOpacity(0.15),
                    thumbColor: Colors.cyanAccent,
                    overlayColor: Colors.cyanAccent.withOpacity(0.2),
                    trackHeight: 3.0,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
                  ),
                  child: Slider(
                    value: position.inMilliseconds.toDouble().clamp(0.0, duration.inMilliseconds.toDouble()),
                    max: duration.inMilliseconds.toDouble() > 0 ? duration.inMilliseconds.toDouble() : 1.0,
                    onChanged: (val) {
                      controller.seek(Duration(milliseconds: val.toInt()));
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(position), style: const TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                      Text(_formatDuration(duration), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Controles principales
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(icon: const Icon(Icons.shuffle, color: Colors.cyanAccent), onPressed: () {}),
              IconButton(
                iconSize: 42,
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                onPressed: () => controller.skipToPrevious(),
              ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.cyanAccent.withOpacity(0.3), blurRadius: 25, spreadRadius: 2)
                  ]
                ),
                child: IconButton(
                  iconSize: 72,
                  icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, color: Colors.cyanAccent),
                  onPressed: () {
                    if (isPlaying) {
                      controller.pause();
                    } else {
                      controller.play();
                    }
                  },
                ),
              ),
              IconButton(
                iconSize: 42,
                icon: const Icon(Icons.skip_next, color: Colors.white),
                onPressed: () => controller.skipToNext(),
              ),
              IconButton(icon: const Icon(Icons.repeat, color: Colors.cyanAccent), onPressed: () {}),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Pestañas inferiores estilo YouTube Music
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, -5))
              ]
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTab(context, 'A CONTINUACIÓN', false, const QueueTab()),
                _buildTab(context, 'LETRA', false, const LyricsTab()),
                _buildTab(context, 'SIMILARES', false, const Center(child: Text('Próximamente', style: TextStyle(color: Colors.white)))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, String text, bool active, Widget content) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0xFF111111),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (_, scrollController) => Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(child: content),
              ],
            ),
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: TextStyle(
              color: active ? Colors.cyanAccent : Colors.white54,
              fontSize: 12,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 1.0,
            )
          ),
          if (active)
            Container(
              margin: const EdgeInsets.only(top: 6),
              height: 3,
              width: 24,
              decoration: BoxDecoration(
                color: Colors.cyanAccent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [const BoxShadow(color: Colors.cyanAccent, blurRadius: 6, spreadRadius: 1)],
              ),
            )
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    if (d.inHours > 0) {
      return "${d.inHours}:$twoDigitMinutes:$twoDigitSeconds";
    } else {
      return "$twoDigitMinutes:$twoDigitSeconds";
    }
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(text, style: const TextStyle(color: Colors.white)),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }
}
