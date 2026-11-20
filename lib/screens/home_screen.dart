import 'package:flutter/material.dart';
import 'package:gamedex/repositories/game_repository.dart';
//import 'package:gamedex/services/auth_service.dart';
import 'package:gamedex/services/igdb_service.dart';
import 'package:gamedex/models/game.dart';
import 'package:gamedex/screens/game_detail_screen.dart';
//import 'package:gamedex/screens/favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GameRepository _repository = GameRepository();
  final IgdbService _igdbService = IgdbService();
  final TextEditingController _searchController = TextEditingController();

  List<Game> jogos = [];

  bool carregando = true;
  bool pesquisando = false;

  String? erro;

  @override
  void initState() {
    super.initState();
    _carregarJogos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // // Logout
  // Future<void> _sair() async {
  //   await AuthService().logout();
  // }

  // Carrega os jogos armazenados no SQLite
  Future<void> _carregarJogos() async {
    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      final resultado = await _repository.getLocalGames();

      if (!mounted) return;

      setState(() {
        jogos = resultado;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = 'Não foi possível carregar os jogos locais.';
      });
    }
  }

  // Pesquisa jogos na IGDB
  Future<void> _pesquisarJogos() async {
    final pesquisa = _searchController.text.trim();

    if (pesquisa.length < 2) {
      return;
    }

    setState(() {
      pesquisando = true;
      erro = null;
    });

    try {
      // Consulta o backend Cloudflare / IGDB
      final resultado = await _igdbService.searchGames(pesquisa);

      // Salva os resultados no SQLite
      await _repository.saveGames(resultado);

      if (!mounted) return;

      setState(() {
        jogos = resultado;
        pesquisando = false;
      });
    } catch (e) {
      // Se a internet falhar, procura no banco local
      try {
        final locais = await _repository.getLocalGames();

        final filtrados = locais.where((game) {
          return game.name.toLowerCase().contains(pesquisa.toLowerCase());
        }).toList();

        if (!mounted) return;

        setState(() {
          jogos = filtrados;
          pesquisando = false;
          erro = filtrados.isEmpty
              ? 'Não foi possível pesquisar online e não há resultados locais.'
              : 'Sem conexão. Exibindo jogos armazenados no dispositivo.';
        });
      } catch (_) {
        if (!mounted) return;

        setState(() {
          pesquisando = false;
          erro = 'Não foi possível realizar a pesquisa.';
        });
      }
    }
  }

  // Limpa a pesquisa e retorna aos jogos locais
  Future<void> _limparPesquisa() async {
    _searchController.clear();
    await _carregarJogos();
  }

  // atualizado card do jogo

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
                        errorBuilder: (context, error, stackTrace) {
                          return _imagemPadrao();
                        },
                      )
                    : _imagemPadrao(),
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
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 17),
                      const SizedBox(width: 4),
                      Text(
                        game.rating > 0
                            ? game.rating.toStringAsFixed(1)
                            : 'Sem avaliação',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  if (game.genres.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      game.genres.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Imagem padrão quando não existe capa
  Widget _imagemPadrao() {
    return Container(
      color: const Color(0xFF292929),
      child: const Center(
        child: Icon(
          Icons.sports_esports,
          color: Colors.deepPurpleAccent,
          size: 55,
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
          'Gamedex',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1C1C1C),

        //adicionado o icone de ver os favoritos
        actions: [
          IconButton(
            onPressed: _carregarJogos,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar jogos',
          ),
        ],
      ),

      body: Column(
        children: [
          // Campo de pesquisa
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _pesquisarJogos(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Pesquisar jogos...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.deepPurpleAccent,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white54),
                  onPressed: _limparPesquisa,
                ),
                filled: true,
                fillColor: const Color(0xFF242424),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Mensagem de erro ou modo offline
          if (erro != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                erro!,
                style: const TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 12,
                ),
              ),
            ),

          // Indicador de carregamento
          if (carregando || pesquisando)
            const LinearProgressIndicator(
              color: Colors.deepPurpleAccent,
              backgroundColor: Color(0xFF242424),
            ),

          // Quantidade de jogos
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jogos encontrados: ${jogos.length}',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                IconButton(
                  onPressed: _carregarJogos,
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.deepPurpleAccent,
                  ),
                  tooltip: 'Atualizar jogos locais',
                ),
              ],
            ),
          ),

          // Lista de jogos
          Expanded(
            child: carregando
                ? const Center(child: CircularProgressIndicator())
                : jogos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.sports_esports,
                          size: 70,
                          color: Colors.deepPurpleAccent,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          _searchController.text.isEmpty
                              ? 'Nenhum jogo armazenado.'
                              : 'Nenhum jogo encontrado.',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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
          ),
        ],
      ),
    );
  }
}
