import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:audio_service/audio_service.dart';
import '../../../core/services/youtube_service.dart';
import '../../../core/services/database_service.dart';
import '../../../main.dart';

final youtubeServiceProvider = Provider<YouTubeService>((ref) {
  final service = YouTubeService();
  ref.onDispose(() => service.dispose());
  return service;
});

final playerStateProvider = StreamProvider<PlaybackState>((ref) {
  return audioHandler.playbackState;
});

final mediaItemProvider = StreamProvider<MediaItem?>((ref) {
  return audioHandler.mediaItem;
});

final audioPositionProvider = StreamProvider<Duration>((ref) {
  return audioHandler.positionStream;
});

final isLikedProvider = StreamProvider.family<bool, String>((ref, videoId) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchIsLiked(videoId);
});

final queueProvider = StreamProvider((ref) {
  return audioHandler.queue;
});

class PlayerController extends Notifier<void> {
  @override
  void build() {}

  Future<void> playVideo(Video video) async {
    final ytService = ref.read(youtubeServiceProvider);
    final db = ref.read(databaseServiceProvider);
    
    final audioUrl = await ytService.getAudioStreamUrl(video.id.value);
    
    if (audioUrl != null) {
      await db.addToHistory(
        video.id.value, 
        video.title, 
        video.author, 
        video.duration?.inMilliseconds ?? 0, 
        video.thumbnails.highResUrl
      );

      final mediaItem = MediaItem(
        id: video.id.value,
        title: video.title,
        artist: video.author,
        duration: video.duration,
        artUri: Uri.parse(video.thumbnails.highResUrl),
      );
      await audioHandler.playUrl(audioUrl, mediaItem);
    } else {
      throw Exception('No se pudo obtener el audio del video.');
    }
  }

  void play() => audioHandler.play();
  void pause() => audioHandler.pause();
  void seek(Duration position) => audioHandler.seek(position);
  void skipToNext() => audioHandler.skipToNext();
  void skipToPrevious() => audioHandler.skipToPrevious();
  
  void dismissQueue() {
    audioHandler.stop();
  }
}

final playerControllerProvider = NotifierProvider<PlayerController, void>(PlayerController.new);
