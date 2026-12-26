import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// A decoded PNG file: its size, its header color type and its RGBA pixels.
final class PngImage {
  PngImage._(this.width, this.height, this.colorType, this._rgba);

  /// Decodes [path] with the engine's codec. Call it inside
  /// `tester.runAsync`, since decoding runs outside the fake clock.
  static Future<PngImage> read(String path) async {
    final bytes = File(path).readAsBytesSync();
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final pixels = await image.toByteData();
    image.dispose();
    codec.dispose();
    return PngImage._(
      image.width,
      image.height,
      bytes[_colorTypeOffset],
      pixels!,
    );
  }

  /// The IHDR color type byte: 2 is RGB, 6 is RGBA.
  static const _colorTypeOffset = 25;
  static const rgbColorType = 2;

  final int width;
  final int height;
  final int colorType;
  final ByteData _rgba;

  /// The pixel at ([x], [y]) as 0xRRGGBBAA.
  int rgbaAt(int x, int y) => _rgba.getUint32((y * width + x) * 4);

  int alphaAt(int x, int y) => rgbaAt(x, y) & 0xFF;

  bool get hasAlphaChannel => colorType != rgbColorType;
}
