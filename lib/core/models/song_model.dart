import 'package:isar/isar.dart';

part 'song_model.g.dart';

@collection
class SongModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String videoId;

  late String title;
  late String artist;
  late int durationMs;
  late String artUrl;

  // Para la biblioteca
  bool isLiked = false;

  // Para el historial de reproducción
  DateTime? lastPlayed;
  // Para descargas offline
  String? localPath;
  
  int playCount = 0;
}
