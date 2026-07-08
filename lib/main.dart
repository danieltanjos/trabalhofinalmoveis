import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/screens/game_screen_cubit.dart';
import 'data/repositories/game_repository.dart';
import 'logic/game_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => GameRepository(),
      child: BlocProvider(
        create: (context) =>
            GameCubit(context.read<GameRepository>())..novoJogo(),
        child: MaterialApp(
          title: 'Termo Flutter',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          ),
          home: const GameScreenCubit(),
        ),
      ),
    );
  }
}
