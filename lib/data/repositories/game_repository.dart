import 'game_repository_api.dart';

class GameRepository {
  final GameRepositoryApi _api = GameRepositoryApi();

  Future<String> buscarPalavra() {
    return _api.buscarPalavra();
  }
}
