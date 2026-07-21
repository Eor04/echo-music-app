import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'package:echo_music/core/services/database_service.dart';
import 'features/library/widgets/library_screen.dart';
import 'core/services/audio_handler.dart';
import 'features/player/widgets/mini_player.dart';
import 'features/player/providers/player_provider.dart';

late AudioPlayerHandler audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  audioHandler = await AudioService.init(
    builder: () => AudioPlayerHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.echomusic.channel.audio',
      androidNotificationChannelName: 'Echo Music',
      androidNotificationOngoing: true,
    ),
  );

  final dbService = DatabaseService();
  await dbService.init();

  runApp(
    ProviderScope(
      overrides: [
        databaseServiceProvider.overrideWithValue(dbService),
      ],
      child: const EchoMusicApp(),
    ),
  );
}

class EchoMusicApp extends StatelessWidget {
  const EchoMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PlatformApp(
      debugShowCheckedModeBanner: false,
      title: 'Echo Music',
      material: (_, __) => MaterialAppData(
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Negro Premium
          primaryColor: Colors.cyanAccent,
          colorScheme: const ColorScheme.dark(
            primary: Colors.cyanAccent,
            secondary: Colors.cyanAccent,
            surface: Color(0xFF121212),
          ),
          sliderTheme: SliderThemeData(
            activeTrackColor: Colors.cyanAccent,
            inactiveTrackColor: Colors.cyan.withOpacity(0.2),
            thumbColor: Colors.cyanAccent,
            trackHeight: 2.0,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
          ),
        ),
      ),
      cupertino: (_, __) => CupertinoAppData(
        theme: const CupertinoThemeData(
          brightness: Brightness.dark,
          primaryColor: Color(0xFF00FFFF), // Cyan
          scaffoldBackgroundColor: Color(0xFF0A0A0A),
          barBackgroundColor: Color(0xFF121212),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                const HomeScreen(),
                const Center(child: Text('Explorar - Próximamente', style: TextStyle(color: Colors.white54))),
                const LibraryScreen(),
              ],
            ),
          ),
          const MiniPlayer(),
        ],
      ),
      bottomNavBar: PlatformNavBar(
        backgroundColor: const Color(0xFF121212),
        currentIndex: _currentIndex,
        itemChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(PlatformIcons(context).home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(PlatformIcons(context).search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(PlatformIcons(context).collections),
            label: 'Library',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: PlatformTextField(
                    controller: _searchController,
                    hintText: 'Search YouTube Music...',
                    onSubmitted: (query) => _performSearch(query, context),
                  ),
                ),
                PlatformIconButton(
                  icon: Icon(PlatformIcons(context).search),
                  onPressed: () => _performSearch(_searchController.text, context),
                ),
              ],
            ),
            const SizedBox(height: 32),
            if (_isLoading)
              PlatformCircularProgressIndicator()
            else
              const Text('Escribe una canción y presiona Buscar'),
          ],
        ),
      ),
    );
  }

  Future<void> _performSearch(String query, BuildContext context) async {
    if (query.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final ytService = ref.read(youtubeServiceProvider);
      final videos = await ytService.searchVideos(query);
      if (videos.isNotEmpty) {
        final controller = ref.read(playerControllerProvider.notifier);
        await controller.playVideo(videos.first);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se encontraron videos.')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
