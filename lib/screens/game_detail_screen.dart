import 'package:flutter/material.dart';
import '../models/game.dart';
import '../repositories/game_repository.dart';
import 'package:gamedex/services/auth_service.dart';
import 'package:gamedex/services/igdb_service.dart';
import 'package:gamedex/models/trailer.dart';
import 'package:url_launcher/url_launcher.dart';

class GameDetailScreen extends StatefulWidget {
  final Game game;

  const GameDetailScreen({super.key, required this.game});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  final GameRepository _repository = GameRepository();

  bool favorito = false;
  bool carregando = true;
  List<Trailer> trailers = [];
  bool carregandoTrailers = true;

  @override
  void initState() {
    super.initState();
    _verificarFavorito();
    _carregarTrailers();
  }

  final IgdbService _igdbService = IgdbService();

  //atualizado para verificar favoritos por id usuario

  Future<void> _verificarFavorito() async {
    final usuario = AuthService().currentUser;

    if (usuario == null) {
      setState(() {
        carregando = false;
      });
      return;
    }

    final resultado = await _repository.isFavorite(widget.game.id, usuario.uid);

    if (!mounted) return;

    setState(() {
      favorito = resultado;
      carregando = false;
    });
  }

  //secao dos trailers

  Widget _secaoTrailers() {
    if (carregandoTrailers) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
      );
    }

    if (trailers.isEmpty) {
      return const Text(
        'Nenhum trailer disponível.',
        style: TextStyle(color: Colors.white70),
      );
    }

    return Column(
      children: trailers.map((trailer) {
        return Card(
          color: const Color(0xFF1E1E1E),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: trailer.previewImage.isNotEmpty
                ? Image.network(
                    trailer.previewImage,
                    width: 90,
                    fit: BoxFit.cover,
                  )
                : const Icon(Icons.play_circle, color: Colors.red, size: 40),
            title: Text(
              trailer.name,
              style: const TextStyle(color: Colors.white),
            ),
            trailing: const Icon(Icons.play_arrow, color: Colors.red),
            onTap: () => _abrirTrailer(trailer.videoUrl),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _carregarTrailers() async {
    try {
      // Primeiro verifica se existem trailers no SQLite.
      final locais = await _repository.getTrailers(widget.game.id);

      if (locais.isNotEmpty) {
        if (!mounted) return;

        setState(() {
          trailers = locais;
          carregandoTrailers = false;
        });

        return;
      }

      // Se nao existirem, consulta a IGDB.
      final resultado = await _igdbService.getGameTrailers(widget.game.id);

      // Salva os trailers recebidos no SQLite.
      for (final trailer in resultado) {
        await _repository.saveTrailer(trailer);
      }

      if (!mounted) return;

      setState(() {
        trailers = resultado;
        carregandoTrailers = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregandoTrailers = false;
      });
    }
  }

  Future<void> _abrirTrailer(String url) async {
    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o trailer.')),
      );
    }
  }

  //atualizado de novo pra corrigir erro

  Future<void> _alternarFavorito() async {
    final usuario = AuthService().currentUser;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para adicionar favoritos.')),
      );
      return;
    }

    try {
      if (favorito) {
        await _repository.removeFavorite(widget.game.id, usuario.uid);
      } else {
        // Garante que os dados do jogo estejam no SQLite.
        await _repository.saveGame(widget.game);

        // Adiciona o favorito e tenta sincronizar com o Firebase.
        await _repository.addFavorite(widget.game.id, usuario.uid);
      }

      if (!mounted) return;

      setState(() {
        favorito = !favorito;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            favorito
                ? 'Jogo adicionado aos favoritos!'
                : 'Jogo removido dos favoritos!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar os favoritos.'),
        ),
      );
    }
  }

  //trecho acima corrigido, testar antes do deploy

  Widget _secao(String titulo, String conteudo) {
    if (conteudo.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            conteudo,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jogo = widget.game;

    return Scaffold(
      backgroundColor: const Color(0xFF101014),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101014),
        title: const Text('Detalhes do jogo'),
        actions: [
          IconButton(
            onPressed: carregando ? null : _alternarFavorito,
            icon: Icon(
              favorito ? Icons.favorite : Icons.favorite_border,
              color: favorito ? Colors.red : Colors.white,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (jogo.backgroundImage.isNotEmpty)
              Image.network(
                jogo.backgroundImage,
                width: double.infinity,
                height: 350,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox(
                  height: 200,
                  child: Center(child: Icon(Icons.videogame_asset, size: 80)),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jogo.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      const SizedBox(width: 6),
                      Text(
                        jogo.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  _secao('Descrição', jogo.description),
                  _secao('Data de lançamento', jogo.released),
                  _secao('Gêneros', jogo.genres.join(', ')),
                  _secao('Plataformas', jogo.platforms.join(', ')),

                  const SizedBox(height: 20),

                  const Text(
                    'Trailers',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  //const SizedBox(height: 15),
                  _secaoTrailers(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
