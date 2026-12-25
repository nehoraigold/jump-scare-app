// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:jump_scare_app/application/movie_list_controller.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';
import 'package:jump_scare_app/screens/main_screen.dart';
import 'package:provider/provider.dart';

/// Hosts [MainScreen] over a controller that has started loading from
/// [reader], the same way the composition root wires it.
class MainScreenHarness extends StatelessWidget {
  const MainScreenHarness(this.reader, {super.key});

  final MovieReader reader;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ChangeNotifierProvider(
          create: (_) => MovieListController(reader)..load(),
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: MainScreen())),
    );
  }
}
