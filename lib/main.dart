import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'package:echo_music/core/services/database_service.dart';
import 'features/library/widgets/library_screen.dart';
import 'core/services/audio_handler.dart';
import 'features/player/widgets/mini_player.dart';
import 'shared/widgets/neon_background.dart';
import 'shared/widgets/splash_screen.dart';
import 'features/home/widgets/home_screen.dart';
import 'features/explore/widgets/explore_screen.dart';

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
          scaffoldBackgroundColor: const Color(0xFF050508),
          primaryColor: const Color(0xFF00FFFF),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00FFFF),
            secondary: Color(0xFF00FFFF),
            surface: Color(0xFF0A0A10),
          ),
          sliderTheme: SliderThemeData(
            activeTrackColor: const Color(0xFF00FFFF),
            inactiveTrackColor: const Color(0xFF00FFFF).withValues(alpha: 0.12),
            thumbColor: const Color(0xFF00FFFF),
            trackHeight: 3.0,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
          ),
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: const Color(0xFF050508),
            selectedItemColor: const Color(0xFF00FFFF),
            unselectedItemColor: Colors.white38,
          ),
        ),
      ),
      cupertino: (_, __) => CupertinoAppData(
        theme: const CupertinoThemeData(
          brightness: Brightness.dark,
          primaryColor: Color(0xFF00FFFF),
          scaffoldBackgroundColor: Color(0xFF050508),
          barBackgroundColor: Color(0xFF0A0A10),
        ),
      ),
      home: SplashScreen(nextScreen: const MainScreen()),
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
      body: NeonBackground(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: const [
                  HomeScreen(),
                  ExploreScreen(),
                  LibraryScreen(),
                ],
              ),
            ),
            const MiniPlayer(),
          ],
        ),
      ),
      bottomNavBar: PlatformNavBar(
        backgroundColor: const Color(0xFF050508),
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
            label: 'Explorar',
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
