import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song_model.dart';
import '../models/playlist_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  throw UnimplementedError('databaseServiceProvider no inicializado');
});

class DatabaseService {
  late final Isar isar;

  Future<void> init() async {
    if (Isar.instanceNames.isEmpty) {
      String? dir;
      if (!kIsWeb) {
        final docDir = await getApplicationDocumentsDirectory();
        dir = docDir.path;
      }
      
      isar = await Isar.open(
        [SongModelSchema, PlaylistModelSchema],
        directory: dir ?? '',
      );
    } else {
      isar = Isar.getInstance()!;
    }
  }

  // --- Favoritos (Pulgar arriba) ---
  Future<void> toggleLike(String videoId, String title, String artist, int durationMs, String artUrl) async {
    final existingSong = await isar.songModels.where().videoIdEqualTo(videoId).findFirst();
    
    await isar.writeTxn(() async {
      if (existingSong != null) {
        existingSong.isLiked = !existingSong.isLiked;
        await isar.songModels.put(existingSong);
      } else {
        final newSong = SongModel()
          ..videoId = videoId
          ..title = title
          ..artist = artist
          ..durationMs = durationMs
          ..artUrl = artUrl
          ..isLiked = true;
        await isar.songModels.put(newSong);
      }
    });
  }

  Future<bool> isLiked(String videoId) async {
    final song = await isar.songModels.where().videoIdEqualTo(videoId).findFirst();
    return song?.isLiked ?? false;
  }
  
  Stream<bool> watchIsLiked(String videoId) {
    return isar.songModels.where().videoIdEqualTo(videoId).watch(fireImmediately: true).map((events) {
      if (events.isEmpty) return false;
      return events.first.isLiked;
    });
  }

  // --- Historial ---
  Future<void> addToHistory(String videoId, String title, String artist, int durationMs, String artUrl) async {
    final existingSong = await isar.songModels.where().videoIdEqualTo(videoId).findFirst();
    
    await isar.writeTxn(() async {
      if (existingSong != null) {
        existingSong.lastPlayed = DateTime.now();
        existingSong.playCount++;
        await isar.songModels.put(existingSong);
      } else {
        final newSong = SongModel()
          ..videoId = videoId
          ..title = title
          ..artist = artist
          ..durationMs = durationMs
          ..artUrl = artUrl
          ..lastPlayed = DateTime.now()
          ..playCount = 1;
        await isar.songModels.put(newSong);
      }
    });
  }

  Stream<List<SongModel>> watchLikedSongs() {
    return isar.songModels.filter().isLikedEqualTo(true).watch(fireImmediately: true);
  }

  Stream<List<SongModel>> watchHistory() {
    return isar.songModels.filter().lastPlayedIsNotNull().sortByLastPlayedDesc().watch(fireImmediately: true);
  }

  // --- Descargas ---
  Future<void> markAsDownloaded(String videoId, String path) async {
    final existingSong = await isar.songModels.where().videoIdEqualTo(videoId).findFirst();
    if (existingSong != null) {
      await isar.writeTxn(() async {
        existingSong.localPath = path;
        await isar.songModels.put(existingSong);
      });
    }
  }

  Stream<List<SongModel>> watchDownloads() {
    return isar.songModels.filter().localPathIsNotNull().watch(fireImmediately: true);
  }

  // --- Playlists ---
  Stream<List<PlaylistModel>> watchPlaylists() {
    return isar.playlistModels.where().watch(fireImmediately: true);
  }

  Future<void> createPlaylist(String name) async {
    final playlist = PlaylistModel()
      ..name = name
      ..createdAt = DateTime.now();
    await isar.writeTxn(() async {
      await isar.playlistModels.put(playlist);
    });
  }

  Future<void> addSongToPlaylist(int playlistId, String videoId) async {
    final playlist = await isar.playlistModels.get(playlistId);
    final song = await isar.songModels.where().videoIdEqualTo(videoId).findFirst();

    if (playlist != null && song != null) {
      await isar.writeTxn(() async {
        playlist.songs.add(song);
        await playlist.songs.save();
      });
    }
  }
}
