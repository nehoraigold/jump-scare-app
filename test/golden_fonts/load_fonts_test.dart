import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'font_source.dart';
import 'load_fonts.dart';

final class _FakeFontSource implements FontSource {
  _FakeFontSource(this.fonts);

  final Map<String, List<ByteData>> fonts;
  int reads = 0;

  @override
  Future<Map<String, List<ByteData>>> read() async {
    reads++;
    return fonts;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('F-8: no sources completes without error', () async {
    await expectLater(loadFonts(const []), completes);
  });

  test('F-8: a source with one family is read and loaded', () async {
    final source = _FakeFontSource({
      'Fake': [ByteData(4)],
    });

    await expectLater(loadFonts([source]), completes);
    expect(source.reads, 1);
  });
}
