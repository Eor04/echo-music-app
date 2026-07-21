import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/lyrics_service.dart';
import '../providers/player_provider.dart';

class LyricsTab extends ConsumerStatefulWidget {
  const LyricsTab({super.key});

  @override
  ConsumerState<LyricsTab> createState() => _LyricsTabState();
}

class _LyricsTabState extends ConsumerState<LyricsTab> {
  final ScrollController _scrollController = ScrollController();
  List<LrcLine> _lrcLines = [];
  bool _isSynced = false;

  @override
  Widget build(BuildContext context) {
    final mediaItem = ref.watch(mediaItemProvider).value;
    final position = ref.watch(audioPositionProvider).value ?? Duration.zero;

    if (mediaItem == null) return const Center(child: Text('Sin pista', style: TextStyle(color: Colors.white54)));

    // Extraer artista limpio para mejor búsqueda
    String artist = mediaItem.artist ?? '';
    if (artist.contains('- Topic')) {
      artist = artist.replaceAll('- Topic', '').trim();
    }

    final lyricsAsync = ref.watch(lyricsFutureProvider((title: mediaItem.title, artist: artist)));

    return lyricsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      error: (e, st) => const Center(child: Text('Error al cargar letras', style: TextStyle(color: Colors.red))),
      data: (lyrics) {
        if (lyrics == null) {
          return const Center(child: Text('No se encontraron letras', style: TextStyle(color: Colors.white54)));
        }

        _parseLyrics(lyrics);

        if (!_isSynced) {
          // Letras planas sin tiempo
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              lyrics,
              style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.5),
              textAlign: TextAlign.center,
            ),
          );
        }

        // Determinar la línea actual
        int currentIndex = 0;
        for (int i = 0; i < _lrcLines.length; i++) {
          if (position >= _lrcLines[i].timestamp) {
            currentIndex = i;
          } else {
            break;
          }
        }

        // Intentar scrollear hacia la línea actual
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients && _lrcLines.isNotEmpty) {
            final offset = (currentIndex * 52.0) - (MediaQuery.of(context).size.height * 0.15);
            if (offset > 0) {
              _scrollController.animateTo(
                offset,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          }
        });

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
          itemCount: _lrcLines.length,
          itemBuilder: (context, index) {
            final line = _lrcLines[index];
            final isActive = index == currentIndex;

            return Container(
              height: 52,
              alignment: Alignment.center,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isActive ? Colors.cyanAccent : Colors.white24,
                  fontSize: isActive ? 24 : 18,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  shadows: isActive ? [const BoxShadow(color: Colors.cyanAccent, blurRadius: 10)] : null,
                  fontFamily: 'Inter',
                ),
                child: Text(line.text),
              ),
            );
          },
        );
      },
    );
  }

  void _parseLyrics(String lyrics) {
    _lrcLines.clear();
    _isSynced = false;

    final lines = lyrics.split('\n');
    final regExp = RegExp(r'\[(\d{2}):(\d{2})\.(\d{2,3})\](.*)');

    for (var line in lines) {
      final match = regExp.firstMatch(line);
      if (match != null) {
        _isSynced = true;
        final minutes = int.parse(match.group(1)!);
        final seconds = int.parse(match.group(2)!);
        var msString = match.group(3)!;
        if (msString.length == 2) msString += '0';
        final milliseconds = int.parse(msString);

        final text = match.group(4)!.trim();
        if (text.isNotEmpty) {
          _lrcLines.add(LrcLine(
            timestamp: Duration(minutes: minutes, seconds: seconds, milliseconds: milliseconds),
            text: text,
          ));
        }
      }
    }
  }
}

class LrcLine {
  final Duration timestamp;
  final String text;

  LrcLine({required this.timestamp, required this.text});
}
