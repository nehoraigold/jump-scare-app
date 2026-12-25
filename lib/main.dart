import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/movie_reader_factory.dart';
import 'app_state.dart';
import 'application/movie_list_controller.dart';
import 'data/backend_uri.dart';
import 'domain/movie_reader.dart';
import 'home_page.dart';
import 'ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final movieReader = MovieReaderFactory.create(
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    bundle: rootBundle,
    createHttpClient: http.Client.new,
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
        theme: AppTheme.build(),
        home: const MyHomePage(),
      ),
    );
  }
}
