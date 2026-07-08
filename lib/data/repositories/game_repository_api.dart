import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

class GameRepositoryApi {
  final String _apiUrl =
      'https://random-word-api.herokuapp.com/word?lang=pt-br&length=5';

  final List<String> _palavrasReserva = [
    'carta',
    'livro',
    'porta',
    'campo',
    'verde',
    'nuvem',
    'sorte',
    'tempo',
    'pedra',
    'festa',
  ];

  Future<String> buscarPalavra() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        if (jsonList.isNotEmpty) {
          final palavra = _limparPalavra(jsonList.first.toString());
          if (_palavraValida(palavra)) {
            return palavra;
          }
        }
      } else {
        throw Exception(
          'Erro ao buscar dados do servidor. Codigo do erro: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Caso a API falhe, o jogo continua com uma palavra local simples.
    }

    return _palavrasReserva[Random().nextInt(_palavrasReserva.length)];
  }

  String _limparPalavra(String palavra) {
    return palavra.toLowerCase().trim();
  }

  bool _palavraValida(String palavra) {
    return RegExp(r'^[a-z]{5}$').hasMatch(palavra);
  }
}
