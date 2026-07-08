abstract class GameState {}

class GameInitial extends GameState {}

class GameLoading extends GameState {}

class GameLoaded extends GameState {
  final String palavra;
  final List<String> tentativas;
  final List<List<int>> resultadoLetras;
  final String mensagem;
  final bool finalizado;

  GameLoaded({
    required this.palavra,
    required this.tentativas,
    required this.resultadoLetras,
    this.mensagem = '',
    this.finalizado = false,
  });
}

class GameError extends GameState {
  final String message;
  GameError(this.message);
}
