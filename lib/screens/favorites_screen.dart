import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gamedex/models/game.dart';
import 'package:gamedex/repositories/game_repository.dart';
import 'game_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final GameRepository _repository = GameRepository();

  List<Game> favoritos = [];
  bool carregando = true;
  String? erro;

  @override
  void initState() {
    super.initState();
    _carregarFavoritos();
  }

  Future<void> _carregarFavoritos() async {
    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      final usuario = FirebaseAuth.instance.currentUser;

      if (usuario == null) {
        throw Exception('Usuário não autenticado.');
      }

      final resultado = await _repository.getFavorites(usuario.uid);

      if (!mounted) return;

      setState(() {
        favoritos = resultado;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = 'Não foi possível carregar os favoritos.';
      });
    }
  }

  Future<void> _removerFavorito(Game game) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) return;

    await _repository.removeFavorite(game.id, usuario.uid);

    if (!mounted) return;

    setState(() {
      favoritos.removeWhere((item) => item.id == game.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Jogo removido dos favoritos.')),
    );
  }

  Widget _cardFavorito(Game game) {
    return Card(
      color: const Color(0xFF1E1E1E),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameDetailScreen(game: game),
            ),
          );

          _carregarFavoritos();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: game.backgroundImage.isNotEmpty
                    ? Image.network(
                        game.backgroundImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.sports_esports,
                            size: 50,
                            color: Colors.deepPurpleAccent,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.sports_esports,
                          size: 50,
                          color: Colors.deepPurpleAccent,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      game.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _removerFavorito(game),
                    icon: const Icon(Icons.favorite, color: Colors.red),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text(
          'Meus Favoritos',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1C1C1C),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _carregarFavoritos,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: carregando
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
            )
          : erro != null
          ? Center(
              child: Text(erro!, style: const TextStyle(color: Colors.white70)),
            )
          : favoritos.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 70,
                    color: Colors.deepPurpleAccent,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Você ainda não possui favoritos.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: favoritos.length,
              itemBuilder: (context, index) {
                return _cardFavorito(favoritos[index]);
              },
            ),
    );
  }
}
