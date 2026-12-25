import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_asset_bundle.dart';
import 'manifest_font_source.dart';

const _manifestKey = ManifestFontSource.manifestKey;

List<int> _manifest(Map<String, List<String>> families) => utf8.encode(
  jsonEncode([
    for (final MapEntry(key: family, value: assets) in families.entries)
      {
        'family': family,
        'fonts': [
          for (final asset in assets) {'asset': asset},
        ],
      },
  ]),
);

Future<Map<String, int>> _familySizes(FakeAssetBundle bundle) async {
  final fonts = await ManifestFontSource(bundle).read();
  return fonts.map((family, files) => MapEntry(family, files.length));
}

void main() {
  test('F-1: reads every family with each of its font files', () async {
    final bundle = FakeAssetBundle({
      _manifestKey: _manifest({
        'E1234': ['fonts/a.ttf', 'fonts/a-italic.ttf'],
        'MaterialIcons': ['fonts/icons.otf'],
      }),
      'fonts/a.ttf': [1],
      'fonts/a-italic.ttf': [2],
      'fonts/icons.otf': [3],
    });

    expect(await _familySizes(bundle), {'E1234': 2, 'MaterialIcons': 1});
  });

  test('F-2: a missing font file throws a StateError naming it', () {
    final bundle = FakeAssetBundle({
      _manifestKey: _manifest({
        'E1234': ['fonts/missing.ttf'],
      }),
    });

    expect(
      ManifestFontSource(bundle).read(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('fonts/missing.ttf'),
        ),
      ),
    );
  });

  test('F-3: a missing manifest throws a StateError naming it', () {
    expect(
      ManifestFontSource(FakeAssetBundle()).read(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains(_manifestKey),
        ),
      ),
    );
  });

  test('F-4: an empty manifest gives no families', () async {
    final bundle = FakeAssetBundle({_manifestKey: utf8.encode('[]')});

    expect(await ManifestFontSource(bundle).read(), isEmpty);
  });
}
