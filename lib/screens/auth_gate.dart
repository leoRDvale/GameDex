import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_screen.dart';
//import 'home_screen.dart';
import 'main_navigation_screen.dart';
import '../services/favorite_sync_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF101014),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
            ),
          );
        }

        if (snapshot.hasData) {
          return HomeWithSync(
            key: ValueKey(snapshot.data!.uid),
            userUid: snapshot.data!.uid,
          );
        }

        return const LoginScreen();
      },
    );
  }
}

class HomeWithSync extends StatefulWidget {
  final String userUid;

  const HomeWithSync({super.key, required this.userUid});

  @override
  State<HomeWithSync> createState() => _HomeWithSyncState();
}

class _HomeWithSyncState extends State<HomeWithSync> {
  final FavoriteSyncService _syncService = FavoriteSyncService();

  bool _sincronizando = true;

  @override
  void initState() {
    super.initState();
    _sincronizar();
  }

  Future<void> _sincronizar() async {
    try {
      await _syncService.processarFila(widget.userUid);
      await _syncService.sincronizarFavoritos(widget.userUid);

      debugPrint('Favoritos sincronizados com sucesso!');
    } catch (e) {
      debugPrint('Erro na sincronização dos favoritos: $e');
    } finally {
      if (mounted) {
        setState(() {
          _sincronizando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sincronizando) {
      return const Scaffold(
        backgroundColor: Color(0xFF101014),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
        ),
      );
    }

    return MainNavigationScreen(userUid: widget.userUid);
  }
}
