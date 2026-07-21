import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import '../../../shared/widgets/neon_list_tile.dart';
import '../../../shared/widgets/cyberpunk_spinner.dart';

class QueueTab extends ConsumerWidget {
  const QueueTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queueAsync = ref.watch(queueProvider);
    final mediaItem = ref.watch(mediaItemProvider).value;
    
    return queueAsync.when(
      loading: () => const Center(child: CyberpunkSpinner(size: 40)),
      error: (e, st) => const Center(child: Text('Error', style: TextStyle(color: Colors.red))),
      data: (queue) {
        if (queue.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.queue_music, size: 48, 
                    color: const Color(0xFF00FFFF).withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                Text('Cola vacía', 
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.4))),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 16, bottom: 64),
          itemCount: queue.length,
          itemBuilder: (context, index) {
            final item = queue[index];
            final isActive = item.id == mediaItem?.id;
            
            return NeonListTile(
              isActive: isActive,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: item.artUri != null 
                    ? Image.network(item.artUri.toString(), 
                        width: 48, height: 48, fit: BoxFit.cover)
                    : Container(width: 48, height: 48, 
                        color: Colors.grey[900],
                        child: const Icon(Icons.music_note, 
                            color: Color(0xFF00FFFF), size: 20)),
              ),
              title: item.title,
              subtitle: item.artist ?? 'Unknown',
              trailing: isActive 
                  ? const Icon(Icons.volume_up, color: Color(0xFF00FFFF), size: 20,
                      shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 6)])
                  : Icon(Icons.reorder, 
                      color: Colors.white.withValues(alpha: 0.2), size: 20),
            );
          },
        );
      }
    );
  }
}
