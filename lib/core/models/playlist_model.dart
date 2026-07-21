import 'package:isar/isar.dart';
import 'song_model.dart';

part 'playlist_model.g.dart';

@collection
class PlaylistModel {
  Id id = Isar.autoIncrement;

  late String name;
  late DateTime createdAt;

  final songs = IsarLinks<SongModel>();
}
