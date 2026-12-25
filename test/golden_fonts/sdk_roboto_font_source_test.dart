import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'sdk_roboto_font_source.dart';

Matcher _stateErrorNaming(String text) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', contains(text)),
);

void main() {
  late Directory fonts;

  setUp(() => fonts = Directory.systemTemp.createTempSync('fonts_test_'));
  tearDown(() => fonts.deleteSync(recursive: true));

  void writeFont(String name) =>
      File('${fonts.path}/$name').writeAsBytesSync([1, 2, 3]);

  test('F-5: reads only the Roboto-*.ttf files as family Roboto', () async {
    writeFont('Roboto-Regular.ttf');
    writeFont('Roboto-Bold.ttf');
    writeFont('RobotoCondensed-Regular.ttf');
    writeFont('Roboto_LICENSE.txt');

    final families = await SdkRobotoFontSource(fonts).read();

    expect(families.keys, [SdkRobotoFontSource.family]);
    expect(families[SdkRobotoFontSource.family], hasLength(2));
  });

  test('F-6: a folder with no Roboto files throws naming the path', () {
    writeFont('RobotoCondensed-Regular.ttf');

    expect(SdkRobotoFontSource(fonts).read(), _stateErrorNaming(fonts.path));
  });

  test('F-7: a missing folder throws a StateError naming the path', () {
    final missing = Directory('${fonts.path}/missing');

    expect(
      SdkRobotoFontSource(missing).read(),
      _stateErrorNaming(missing.path),
    );
  });
}
