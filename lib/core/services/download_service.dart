import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_service.dart';

final downloadServiceProvider = Provider<DownloadService>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return DownloadService(db);
});

class DownloadService {
  final DatabaseService db;
  DownloadService(this.db);

  Future<void> downloadAudio(String url, String videoId, String title) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final docDir = await getApplicationDocumentsDirectory();
        final downloadsDir = Directory('${docDir.path}/downloads');
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }
        
        // Limpiar el título para el nombre de archivo
        final safeTitle = title.replaceAll(RegExp(r'[^a-zA-Z0-9_\-\.]'), '_');
        final filePath = '${downloadsDir.path}/${safeTitle}_$videoId.mp3';
        
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        
        // Marcar en la base de datos
        await db.markAsDownloaded(videoId, filePath);
      }
    } catch (e) {
      print('Error en la descarga: $e');
    }
  }
}
