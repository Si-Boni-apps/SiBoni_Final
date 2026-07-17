import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../backend/providers/auth_provider.dart';
import '../backend/providers/game_provider.dart';
import '../backend/providers/progress_provider.dart';

import 'screens/auth/login.dart';
import 'screens/auth/login2.dart';

import 'screens/dashboad/beranda.dart';
import 'screens/dashboad/profil.dart';
import 'screens/dashboad/Progres.dart';
import 'screens/dashboad/main_navigation.dart';
import 'screens/edukasi/body_animasi.dart';
import 'screens/edukasi/tubuhku_rahasiaku.dart';
import 'screens/edukasi/tubuhku_rahasiaku2.dart';
import 'screens/edukasi/video_animasi.dart';
import 'screens/game/game.dart';
import 'screens/game/game_menjodohkan.dart';
import 'screens/game/game_mewarnai.dart';
import 'screens/game/puzzle/game_puzzle.dart';
import 'screens/game/puzzle/game_puzzle2.dart';
import 'screens/game/puzzle/game_puzzle3.dart';
import 'screens/game/puzzle/game_puzzle4.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sahabat Boni',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/Login2',
      routes: {
        '/Login': (context) => const Login(),
        '/Login2': (context) => const Login2(),
        '/MainNavigation': (context) => const MainNavigation(),
        '/Beranda': (context) => const Beranda(),
        '/Profil': (context) => const Profil(),
        '/Progres': (context) => const Progres(),
        '/BodyAnimasi': (context) => const BodyAnimasi(),
        '/TubuhkuRahasiaku': (context) => const TubuhkuRahasiaku(),
        '/TubuhkuRahasiaku2': (context) => const TubuhkuRahasiaku2(),
        '/VideoAnimasi': (context) => const VideoAnimasi(),
        '/Game': (context) => const Game(),
        '/GameMenjodohkan': (context) => const GameMenjodohkan(),
        '/GameMewarnai': (context) => const GameMewarnai(),
        '/GamePuzzle': (context) => const GamePuzzle(),
        '/GamePuzzle2': (context) => const GamePuzzle2(),
        '/GamePuzzle3': (context) => const GamePuzzle3(),
        '/GamePuzzle4': (context) => const GamePuzzle4(),
      },
    );
  }
}
