import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import '../../../shared/widgets/neon_equalizer.dart';
import 'player_screen.dart';
import '../../../shared/widgets/cyberpunk_page_transition.dart';
import '../../../shared/widgets/crt_scanlines.dart';

class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer>
    with SingleTickerProviderStateMixin {
  late AnimationController _playPauseController;
  late Animation<double> _playPauseScale;

  @override
  void initState() {
    super.initState();
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _playPauseScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _playPauseController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _playPauseController.dispose();
    super.dispose();
  }

  void _animatePlayPause() {
    _playPauseController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final mediaItem = ref.watch(mediaItemProvider).value;
    final playbackState = ref.watch(playerStateProvider).value;
    final position = ref.watch(audioPositionProvider).value ?? Duration.zero;
    
    if (mediaItem == null) return const SizedBox.shrink();

    final isPlaying = playbackState?.playing ?? false;
    final controller = ref.read(playerControllerProvider.notifier);
    final duration = mediaItem.duration ?? Duration.zero;
    final double progress = duration.inMilliseconds > 0 ? position.inMilliseconds / duration.inMilliseconds : 0.0;

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < 0) {
          Navigator.of(context).push(
            CyberpunkPageRoute(page: const PlayerScreen()),
          );
        }
      },
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! > 0) {
            controller.skipToPrevious();
          } else if (details.primaryVelocity! < 0) {
            controller.skipToNext();
          }
        }
      },
      onTap: () {
        Navigator.of(context).push(
          CyberpunkPageRoute(page: const PlayerScreen()),
        );
      },
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          // Glassmorphism effect
          color: const Color(0xFF0A0A10).withValues(alpha: 0.85),
          border: Border(
            top: BorderSide(
              color: const Color(0xFF00FFFF).withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00FFFF).withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, -3),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Scanlines de fondo sutiles
            const Positioned.fill(
              child: CrtScanlines(opacity: 0.05),
            ),
            // Contenido principal
            Row(
              children: [
                // Thumbnail con borde neón sutil
                if (mediaItem.artUri != null)
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.35),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00FFFF).withValues(alpha: 0.1),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.network(
                        mediaItem.artUri.toString(),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                const SizedBox(width: 4),

                // Mini ecualizador cuando está reproduciendo
                MiniNeonEqualizer(isPlaying: isPlaying),

                const SizedBox(width: 8),

                // Título y artista
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        mediaItem.title, 
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis, 
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 13,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        mediaItem.artist ?? 'Unknown', 
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF00FFFF),
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                // Botones de control
                IconButton(
                  color: Colors.white70,
                  icon: const Icon(Icons.skip_previous, size: 28),
                  onPressed: () => controller.skipToPrevious(),
                ),
                
                // Botón play/pausa con micro-animación
                AnimatedBuilder(
                  animation: _playPauseScale,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _playPauseScale.value,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: isPlaying
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF00FFFF).withValues(alpha: 0.2),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: IconButton(
                          color: const Color(0xFF00FFFF),
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: FadeTransition(opacity: animation, child: child),
                              );
                            },
                            child: Icon(
                              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                              key: ValueKey(isPlaying),
                              size: 38,
                            ),
                          ),
                          onPressed: () {
                            _animatePlayPause();
                            if (isPlaying) {
                              controller.pause();
                            } else {
                              controller.play();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(width: 4),
              ],
            ),

            // Barra de progreso neón con glow
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 2.5,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00FFFF).withValues(alpha: 0.4),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: const Color(0xFF00FFFF).withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00FFFF)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
