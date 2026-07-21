import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';

class QueueTab extends ConsumerWidget {
  const QueueTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queueAsync = ref.watch(queueProvider);
    final mediaItem = ref.watch(mediaItemProvider).value;
    
    return queueAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      error: (e, st) => const Center(child: Text('Error', style: TextStyle(color: Colors.red))),
      data: (queue) {
        if (queue.isEmpty) {
          return const Center(child: Text('Cola vacía', style: TextStyle(color: Colors.white54)));
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 16, bottom: 64, left: 16, right: 16),
          itemCount: queue.length,
          itemBuilder: (context, index) {
            final item = queue[index];
            final isPlaying = item.id == mediaItem?.id;
            
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: item.artUri != null 
                    ? Image.network(item.artUri.toString(), width: 48, height: 48, fit: BoxFit.cover)
                    : Container(width: 48, height: 48, color: Colors.grey[900]),
              ),
              title: Text(
                item.title, 
                style: TextStyle(
                  color: isPlaying ? Colors.cyanAccent : Colors.white, 
                  fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal
                ), 
                maxLines: 1
              ),
              subtitle: Text(item.artist ?? 'Unknown', style: const TextStyle(color: Colors.white54), maxLines: 1),
              trailing: isPlaying 
                  ? const Icon(Icons.volume_up, color: Colors.cyanAccent)
                  : const Icon(Icons.reorder, color: Colors.white30),
            );
          },
        );
      }
    );
  }
}
