import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gamedex/screens/auth_gate.dart';

import 'firebase_options.dart';
//import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  //teste se o firebase estava inicializando
  //print('Firebase inicializado: ${Firebase.apps.isNotEmpty}');

  runApp(const GamedexApp());
}

class GamedexApp extends StatelessWidget {
  const GamedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gamedex',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const AuthGate(),
    );
  }
}
