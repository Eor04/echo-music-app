import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import 'player_screen.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          // Swipe up to expand
          Navigator.of(context).push(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (context) => const PlayerScreen(),
            ),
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
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (context) => const PlayerScreen(),
          ),
        );
      },
      child: Container(
        height: 66, // 64 + 2 progress
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F0F), // Premium dark
          border: Border(
            top: BorderSide(color: Colors.cyanAccent.withOpacity(0.2), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            )
          ]
        ),
        child: Stack(
          children: [
            Row(
              children: [
                if (mediaItem.artUri != null)
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.cyanAccent.withOpacity(0.3), width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: Image.network(mediaItem.artUri.toString(), width: 48, height: 48, fit: BoxFit.cover),
                    ),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        mediaItem.title, 
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis, 
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)
                      ),
                      Text(
                        mediaItem.artist ?? 'Unknown', 
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.cyanAccent, fontSize: 12)
                      ),
                    ],
                  ),
                ),
                IconButton(
                  color: Colors.white,
                  icon: const Icon(Icons.skip_previous, size: 28),
                  onPressed: () => controller.skipToPrevious(),
                ),
                IconButton(
                  color: Colors.cyanAccent,
                  icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, size: 36),
                  onPressed: () {
                    if (isPlaying) {
                      controller.pause();
                    } else {
                      controller.play();
                    }
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(color: Colors.cyanAccent.withOpacity(0.5), blurRadius: 2, spreadRadius: 1)
                  ]
                ),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
