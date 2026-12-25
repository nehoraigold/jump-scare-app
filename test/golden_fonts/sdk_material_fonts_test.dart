import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'sdk_material_fonts.dart';

void main() {
  test('F-9: without FLUTTER_ROOT it says to run through flutter test', () {
    for (final environment in [
      <String, String>{},
      {'FLUTTER_ROOT': ''},
    ]) {
      expect(
        () => sdkMaterialFonts(environment),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('must run through `flutter test`'),
          ),
        ),
      );
    }
  });

  test('F-9: the folder is the SDK artifact cache for Material fonts', () {
    final separator = Platform.pathSeparator;

    final folder = sdkMaterialFonts({'FLUTTER_ROOT': 'sdk'});

    expect(
      folder.path,
      ['sdk', 'bin', 'cache', 'artifacts', 'material_fonts'].join(separator),
    );
  });

  test('E-5: the pinned SDK ships Roboto where the config looks', () {
    final folder = sdkMaterialFonts(Platform.environment);

    expect(File('${folder.path}/Roboto-Regular.ttf').existsSync(), isTrue);
  });
}
