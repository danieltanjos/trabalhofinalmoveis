import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/game_cubit.dart';
import '../../logic/game_state.dart';

class GameScreenCubit extends StatefulWidget {
  const GameScreenCubit({super.key});

  @override
  State<GameScreenCubit> createState() => _GameScreenCubitState();
}

class _GameScreenCubitState extends State<GameScreenCubit> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            _controller.clear();
            context.read<GameCubit>().novoJogo();
          },
        ),
        title: const Text('Termo Flutter'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showRegrasDialog(context),
          ),
        ],
      ),
      body: BlocBuilder<GameCubit, GameState>(
        builder: (context, state) {
          if (state is GameLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is GameLoaded) {
            return _buildJogo(context, state);
          } else if (state is GameError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildJogo(BuildContext context, GameLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _buildGrade(state),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            enabled: !state.finalizado,
            maxLength: 5,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Digite sua tentativa',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.finalizado
                  ? null
                  : () {
                      context
                          .read<GameCubit>()
                          .enviarTentativa(_controller.text);
                      _controller.clear();
                    },
              child: const Text('Enviar tentativa'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            state.mensagem,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrade(GameLoaded state) {
    return Column(
      children: List.generate(6, (linha) {
        final tentativa =
            linha < state.tentativas.length ? state.tentativas[linha] : '';
        final resultado = linha < state.resultadoLetras.length
            ? state.resultadoLetras[linha]
            : List<int>.filled(5, 0);

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (coluna) {
            final letra =
                coluna < tentativa.length ? tentativa[coluna].toUpperCase() : '';
            return Container(
              width: 52,
              height: 52,
              margin: const EdgeInsets.all(4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _corCasa(linha < state.tentativas.length
                    ? resultado[coluna]
                    : -1),
                border: Border.all(color: Colors.black26),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                letra,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            );
          }),
        );
      }),
    );
  }

  Color _corCasa(int valor) {
    if (valor == 2) return Colors.green;
    if (valor == 1) return Colors.amber;
    if (valor == 0) return Colors.grey;
    return Colors.white;
  }

  void _showRegrasDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Regras do Jogo'),
          content: const Text(
            'Descubra a palavra secreta de 5 letras.\n'
            'Voce tem 6 tentativas.\n'
            'Verde significa letra certa no lugar certo.\n'
            'Amarelo significa letra existente na palavra, mas no lugar errado.\n'
            'Cinza significa letra que nao existe na palavra.\n'
            'Use o botao de reset para iniciar uma nova partida.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }
}
