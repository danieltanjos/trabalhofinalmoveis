import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/game_repository.dart';
import 'game_state.dart';

class GameCubit extends Cubit<GameState> {
  final GameRepository repository;

  GameCubit(this.repository) : super(GameInitial());

  void novoJogo() async {
    emit(GameLoading());

    try {
      final palavra = await repository.buscarPalavra();

      emit(GameLoaded(
        palavra: palavra,
        tentativas: const [],
        resultadoLetras: const [],
      ));
    } catch (e) {
      emit(GameError('Nao foi possivel iniciar o jogo.'));
    }
  }

  void enviarTentativa(String texto) {
    if (state is! GameLoaded) return;

    final currentState = state as GameLoaded;
    if (currentState.finalizado) return;

    final tentativa = texto.toLowerCase().trim();
    if (!RegExp(r'^[a-z]{5}$').hasMatch(tentativa)) {
      emit(GameLoaded(
        palavra: currentState.palavra,
        tentativas: currentState.tentativas,
        resultadoLetras: currentState.resultadoLetras,
        mensagem: 'Digite uma palavra com exatamente 5 letras.',
        finalizado: currentState.finalizado,
      ));
      return;
    }

    final novasTentativas = [...currentState.tentativas, tentativa];
    final novoResultado = [
      ...currentState.resultadoLetras,
      _compararPalavra(tentativa, currentState.palavra),
    ];

    final venceu = tentativa == currentState.palavra;
    final perdeu = novasTentativas.length == 6 && !venceu;
    final finalizado = venceu || perdeu;

    String mensagem = '';

    if (venceu) {
      mensagem = 'Voce venceu!';
    } else if (perdeu) {
      mensagem = 'Voce perdeu! Palavra correta: ${currentState.palavra}';
    }

    emit(GameLoaded(
      palavra: currentState.palavra,
      tentativas: novasTentativas,
      resultadoLetras: novoResultado,
      mensagem: mensagem,
      finalizado: finalizado,
    ));
  }

  List<int> _compararPalavra(String tentativa, String palavra) {
    final resultado = List<int>.filled(5, 0);
    final letrasUsadas = List<bool>.filled(5, false);

    for (int i = 0; i < 5; i++) {
      if (tentativa[i] == palavra[i]) {
        resultado[i] = 2;
        letrasUsadas[i] = true;
      }
    }

    for (int i = 0; i < 5; i++) {
      if (resultado[i] == 2) continue;

      for (int j = 0; j < 5; j++) {
        if (!letrasUsadas[j] && tentativa[i] == palavra[j]) {
          resultado[i] = 1;
          letrasUsadas[j] = true;
          break;
        }
      }
    }

    return resultado;
  }
}
