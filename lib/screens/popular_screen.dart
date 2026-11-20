import 'package:flutter/material.dart';

import '../models/game.dart';
import '../services/igdb_service.dart';
import 'game_detail_screen.dart';

class PopularScreen extends StatefulWidget {
  const PopularScreen({super.key});

  @override
  State<PopularScreen> createState() => _PopularScreenState();
}

class _PopularScreenState extends State<PopularScreen> {
  final IgdbService _igdbService = IgdbService();

  List<Game> jogos = [];
  bool carregando = true;
  String? erro;

  @override
  void initState() {
    super.initState();
    _carregarJogosPopulares();
  }

  Future<void> _carregarJogosPopulares() async {
    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      final resultado = await _igdbService.getPopularGames();

      if (!mounted) return;

      setState(() {
        jogos = resultado;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = 'Não foi possível carregar os jogos populares.';
        carregando = false;
      });
    }
  }

  Widget _cardJogo(Game game) {
    return Card(
      color: const Color(0xFF1E1E1E),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameDetailScreen(game: game),
            ),
          );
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 5),
                      Text(
                        game.rating.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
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
          'Jogos Mais Populares',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1C1C1C),
        actions: [
          IconButton(
            onPressed: _carregarJogosPopulares,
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    erro!,
                    style: const TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _carregarJogosPopulares,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            )
          : jogos.isEmpty
          ? const Center(
              child: Text(
                'Nenhum jogo popular encontrado.',
                style: TextStyle(color: Colors.white70),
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
              itemCount: jogos.length,
              itemBuilder: (context, index) {
                return _cardJogo(jogos[index]);
              },
            ),
    );
  }
}
