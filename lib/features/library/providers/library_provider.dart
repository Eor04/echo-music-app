import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/database_service.dart';
import '../../../core/models/song_model.dart';
import '../../../core/models/playlist_model.dart';

final likedSongsProvider = StreamProvider<List<SongModel>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchLikedSongs();
});

final historyProvider = StreamProvider<List<SongModel>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchHistory();
});

final downloadsProvider = StreamProvider<List<SongModel>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchDownloads();
});

final playlistsProvider = StreamProvider<List<PlaylistModel>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchPlaylists();
});
