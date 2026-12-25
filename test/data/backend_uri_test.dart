import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/data/backend_uri.dart';

void main() {
  test('AC-4: keeps an https host and ends the path in a slash', () {
    final uri = BackendUri.parse('https://api.example.com');

    expect(uri.scheme, 'https');
    expect(uri.host, 'api.example.com');
    expect(uri.path, endsWith('/'));
  });

  test('AC-5: resolves movies under a base path with or without a slash', () {
    for (final raw in [
      'https://api.example.com/v1',
      'https://api.example.com/v1/',
    ]) {
      expect(
        BackendUri.parse(raw).resolve('movies').toString(),
        'https://api.example.com/v1/movies',
        reason: raw,
      );
    }
  });

  test('AC-6: an unset value throws an ArgumentError naming BACKEND_URL', () {
    expect(
      () => BackendUri.parse(''),
      throwsA(
        isA<ArgumentError>().having(
          (error) => '${error.name} ${error.message}',
          'name and message',
          contains('BACKEND_URL'),
        ),
      ),
    );
  });

  test('AC-7: rejects non-https, relative, hostless, query and fragment', () {
    const invalid = [
      'http://api.example.com',
      '/movies',
      'api.example.com',
      'https://',
      'https://api.example.com/?key=value',
      'https://api.example.com/#top',
    ];
    for (final raw in invalid) {
      expect(() => BackendUri.parse(raw), throwsArgumentError, reason: raw);
    }
  });
}
