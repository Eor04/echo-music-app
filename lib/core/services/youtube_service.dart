import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class YouTubeService {
  final YoutubeExplode _yt = YoutubeExplode();

  Future<String?> getAudioStreamUrl(String videoId) async {
    if (kIsWeb) {
      // Audio de prueba público libre de CORS para desarrollo web
      return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
    }

    try {
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      final audioInfo = manifest.audioOnly.withHighestBitrate();
      return audioInfo.url.toString();
    } catch (e) {
      throw Exception('Error stream: $e');
    }
  }

  Future<List<Video>> searchVideos(String query) async {
    if (kIsWeb) {
      // Mock result para evitar cualquier problema de red/CORS en Web
      return [
        Video(
          VideoId('dQw4w9WgXcQ'),
          'Canción de Prueba Web ($query)',
          'Desarrollo Web',
          ChannelId('UC_x5XG1OV2P6uZZ5FSM9Ttw'), // dummy channel ID
          null,
          '',
          null,
          '',
          const Duration(minutes: 6, seconds: 12),
          ThumbnailSet('dQw4w9WgXcQ'),
          [],
          Engagement(1000, 0, 0),
          false,
        )
      ];
    }

    try {
      final searchResult = await _yt.search.search(query);
      return searchResult.toList();
    } catch (e) {
      throw Exception('Search error: $e');
    }
  }

  void dispose() {
    _yt.close();
  }
}
