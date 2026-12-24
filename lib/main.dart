// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'application/movie_list_controller.dart';
import 'data/backend_uri.dart';
import 'data/http_movie_reader.dart';
import 'domain/movie_reader.dart';
import 'home_page.dart';

void main() {
  final movieReader = HttpMovieReader(
    client: http.Client(),
    baseUri: BackendUri.parse(
      const String.fromEnvironment(BackendUri.environmentKey),
    ),
  );
  runApp(MyApp(movieReader: movieReader));
}

class MyApp extends StatelessWidget {
  const MyApp({required this.movieReader, super.key});

  final MovieReader movieReader;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(
          create: (_) => MovieListController(movieReader)..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Jump Scare Alert',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.greenAccent),
        ),
        home: const MyHomePage(),
      ),
    );
  }
}
