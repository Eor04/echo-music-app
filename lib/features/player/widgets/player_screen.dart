import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import '../../../core/services/database_service.dart';
import '../../../core/services/download_service.dart';
import '../../../shared/widgets/neon_background.dart';
import '../../../shared/widgets/neon_equalizer.dart';
import '../../../shared/widgets/neon_border_frame.dart';
import '../../../shared/widgets/animated_play_button.dart';
import '../../../shared/widgets/animated_like_button.dart';
import '../../../shared/widgets/glitch_text.dart';
import '../../../shared/widgets/holographic_shimmer.dart';
import '../../../shared/widgets/neon_waveform_slider.dart';
import '../../../shared/widgets/crt_scanlines.dart';
import '../../../shared/widgets/neon_particles.dart';
import '../../../shared/widgets/neon_snackbar.dart';
import 'lyrics_tab.dart';
import 'queue_tab.dart';
import '../../../main.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen>
    with TickerProviderStateMixin {
  late AnimationController _tabGlowController;

  @override
  void initState() {
    super.initState();
    _tabGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tabGlowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      backgroundColor: const Color(0xFF050505),
      body: NeonBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: NeonParticles(isPlaying: isPlaying, particleCount: 20),
            ),
            const Positioned.fill(
              child: CrtScanlines(opacity: 0.04),
            ),
            SafeArea(
              child: Column(
                children: [
                  // App Bar personalizado
                  _buildAppBar(context, controller, mediaItem, ref),

                  // Portada con ecualizador y borde neón
                  Expanded(
                    child: _buildArtworkSection(mediaItem, isPlaying),
                  ),

                  // Info de la pista + botón Like
                  _buildTrackInfo(mediaItem, ref),

                  const SizedBox(height: 12),

                  // Barra de progreso neón
                  _buildProgressBar(position, duration, isPlaying, controller),

                  const SizedBox(height: 8),

                  // Controles principales
                  _buildControls(isPlaying, controller),

                  const SizedBox(height: 20),

                  // Pestañas inferiores
                  _buildBottomTabs(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, PlayerController controller,
      dynamic mediaItem, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down,
                color: Color(0xFF00FFFF), size: 32),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Expanded(
            child: GlitchText(
              text: 'REPRODUCIENDO AHORA',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
                letterSpacing: 3.0,
                fontWeight: FontWeight.w600,
              ),
              glitchInterval: Duration(seconds: 5),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF00FFFF)),
            onPressed: () => _showOptionsMenu(context, controller, mediaItem, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkSection(dynamic mediaItem, bool isPlaying) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ecualizador detrás de la portada
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: NeonEqualizer(
                isPlaying: isPlaying,
                barCount: 40,
                height: 80,
                barWidth: 2.5,
              ),
            ),

            // Portada con borde neón animado
            NeonBorderFrame(
              borderRadius: 20,
              padding: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: HolographicShimmer(
                    child: mediaItem.artUri != null
                        ? Image.network(
                            mediaItem.artUri.toString(),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildPlaceholderArt(),
                          )
                        : _buildPlaceholderArt(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderArt() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[900]!,
            Colors.grey[850]!,
          ],
        ),
      ),
      child: const Icon(Icons.music_note, color: Color(0xFF00FFFF), size: 64),
    );
  }

  Widget _buildTrackInfo(dynamic mediaItem, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mediaItem.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  mediaItem.artist ?? 'Unknown',
                  style: const TextStyle(
                    color: Color(0xFF00FFFF),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Botón Like animado
          Consumer(
            builder: (context, ref, child) {
              final isLikedAsync = ref.watch(isLikedProvider(mediaItem.id));
              final isLiked = isLikedAsync.value ?? false;
              return AnimatedLikeButton(
                isLiked: isLiked,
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
            },
          ),
          IconButton(
            icon: const Icon(Icons.thumb_down_outlined, color: Colors.white30),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(
      Duration position, Duration duration, bool isPlaying, PlayerController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          NeonWaveformSlider(
            value: position.inMilliseconds.toDouble(),
            max: duration.inMilliseconds.toDouble(),
            isPlaying: isPlaying,
            onChanged: (val) {
              controller.seek(Duration(milliseconds: val.toInt()));
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(position),
                style: const TextStyle(
                  color: Color(0xFF00FFFF),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _formatDuration(duration),
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControls(bool isPlaying, PlayerController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlIcon(Icons.shuffle, () {}, size: 24),
        _buildControlIcon(Icons.skip_previous, () => controller.skipToPrevious(),
            size: 40, color: Colors.white),
        AnimatedPlayButton(
          isPlaying: isPlaying,
          size: 72,
          onPressed: () {
            if (isPlaying) {
              controller.pause();
            } else {
              controller.play();
            }
          },
        ),
        _buildControlIcon(Icons.skip_next, () => controller.skipToNext(),
            size: 40, color: Colors.white),
        _buildControlIcon(Icons.repeat, () {}, size: 24),
      ],
    );
  }

  Widget _buildControlIcon(IconData icon, VoidCallback onPressed,
      {double size = 24, Color color = const Color(0xFF00FFFF)}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        splashColor: const Color(0xFF00FFFF).withValues(alpha: 0.1),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, color: color, size: size),
        ),
      ),
    );
  }

  Widget _buildBottomTabs(BuildContext context) {
    return AnimatedBuilder(
      animation: _tabGlowController,
      builder: (context, child) {
        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0F).withValues(alpha: 0.9),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border(
              top: BorderSide(
                color: const Color(0xFF00FFFF)
                    .withValues(alpha: 0.1 + _tabGlowController.value * 0.08),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTab(context, 'A CONTINUACIÓN', const QueueTab()),
              _buildTab(context, 'LETRA', const LyricsTab()),
              _buildTab(context, 'SIMILARES',
                  const Center(child: Text('Próximamente', style: TextStyle(color: Colors.white)))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTab(BuildContext context, String text, Widget content) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: const Color(0xFF00FFFF).withValues(alpha: 0.1),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: const Color(0xFF0A0A0F),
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
                      color: const Color(0xFF00FFFF).withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(child: content),
                ],
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, PlayerController controller,
      dynamic mediaItem, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A0A0F),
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
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF00FFFF).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Encabezado con la canción actual
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: mediaItem.artUri != null
                      ? Image.network(mediaItem.artUri.toString(),
                          width: 48, height: 48, fit: BoxFit.cover)
                      : Container(width: 48, height: 48, color: Colors.grey[900]),
                ),
                title: Text(mediaItem.title,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                    maxLines: 1),
                subtitle: Text(mediaItem.artist ?? 'Unknown',
                    style: const TextStyle(color: Color(0xFF00FFFF)),
                    maxLines: 1),
              ),
              Divider(color: const Color(0xFF00FFFF).withValues(alpha: 0.1)),
              // Lista de Opciones
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildMenuItem(context, Icons.radio, 'Comenzar mix', () {}),
                    _buildMenuItem(
                        context, Icons.playlist_play, 'Reproducir a continuación',
                        () {
                      final currentQueue = audioHandler.queue.value;
                      final currentIndex = currentQueue.indexOf(mediaItem);
                      if (currentIndex != -1) {
                        audioHandler.insertQueueItem(
                            currentIndex + 1, mediaItem);
                      }
                      showNeonSnackBar(context, 'Se agregó para reproducir a continuación');
                    }),
                    _buildMenuItem(
                        context, Icons.queue_music, 'Agregar a la fila', () {
                      audioHandler.addQueueItem(mediaItem);
                      showNeonSnackBar(context, 'Se agregó a la fila de reproducción');
                    }),
                    _buildMenuItem(
                        context, Icons.library_add, 'Guardar en la biblioteca',
                        () {
                      final db = ref.read(databaseServiceProvider);
                      db.toggleLike(
                          mediaItem.id,
                          mediaItem.title,
                          mediaItem.artist ?? '',
                          mediaItem.duration?.inMilliseconds ?? 0,
                          mediaItem.artUri.toString());
                      showNeonSnackBar(context, 'Guardado en la biblioteca');
                    }),
                    _buildMenuItem(context, Icons.download, 'Descargar', () {
                      final ytService = ref.read(youtubeServiceProvider);
                      ytService
                          .getAudioStreamUrl(mediaItem.id)
                          .then((url) {
                        if (url != null) {
                          ref
                              .read(downloadServiceProvider)
                              .downloadAudio(url, mediaItem.id, mediaItem.title);
                          showNeonSnackBar(context, 'Descargando audio...',
                            icon: Icons.downloading);
                        }
                      });
                    }),
                    _buildMenuItem(
                        context, Icons.playlist_add, 'Guardar en una playlist',
                        () {
                      final db = ref.read(databaseServiceProvider);
                      db.createPlaylist('Mi Playlist Nueva').then((_) {
                        showNeonSnackBar(context, 'Playlist creada con éxito');
                      });
                    }),
                    _buildMenuItem(
                        context, Icons.remove_circle_outline, 'Quitar de la fila',
                        () {
                      audioHandler.removeQueueItem(mediaItem);
                    }),
                    _buildMenuItem(
                        context, Icons.album_outlined, 'Ir al álbum', () {}),
                    _buildMenuItem(
                        context, Icons.person_outline, 'Ir al artista', () {}),
                    _buildMenuItem(context, Icons.people_outline,
                        'Ver créditos de la canción', () {}),
                    _buildMenuItem(context, Icons.share, 'Compartir', () {}),
                    _buildMenuItem(
                        context, Icons.flag_outlined, 'Denunciar', () {}),
                    _buildMenuItem(context, Icons.push_pin_outlined,
                        'Fijar en Volver a escuchar', () {}),
                    ListTile(
                      leading: const Icon(Icons.delete_sweep,
                          color: Color(0xFF00FFFF)),
                      title: const Text('Descartar fila',
                          style: TextStyle(color: Colors.white)),
                      onTap: () {
                        controller.dismissQueue();
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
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
  }

  Widget _buildMenuItem(
      BuildContext context, IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(text, style: const TextStyle(color: Colors.white)),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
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
}
