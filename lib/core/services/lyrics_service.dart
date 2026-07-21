import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final lyricsServiceProvider = Provider<LyricsService>((ref) => LyricsService());

final lyricsFutureProvider = FutureProvider.family<String?, ({String title, String artist})>((ref, params) async {
  final service = ref.watch(lyricsServiceProvider);
  return service.getLyrics(params.title, params.artist);
});

class LyricsService {
  final String _baseUrl = 'https://lrclib.net/api';

  Future<String?> getLyrics(String title, String artist) async {
    try {
      final uri = Uri.parse('$_baseUrl/search?track_name=${Uri.encodeComponent(title)}&artist_name=${Uri.encodeComponent(artist)}');
      
      final response = await http.get(uri, headers: {
        'User-Agent': 'EchoMusicApp/1.0.0 (https://github.com/tu-usuario/echo_music)'
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          // Tomar el primer resultado
          final firstResult = data.first;
          
          // Priorizar syncedLyrics (LRC)
          final syncedLyrics = firstResult['syncedLyrics'] as String?;
          if (syncedLyrics != null && syncedLyrics.isNotEmpty) {
            return syncedLyrics;
          }
          
          // Fallback a letras planas
          final plainLyrics = firstResult['plainLyrics'] as String?;
          if (plainLyrics != null && plainLyrics.isNotEmpty) {
            return plainLyrics;
          }
        }
      }
    } catch (e) {
      print('Error al buscar letras: $e');
    }
    return null; // Si no hay letras o hay error
  }
}
