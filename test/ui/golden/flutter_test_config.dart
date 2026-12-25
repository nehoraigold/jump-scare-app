import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../golden_fonts/load_fonts.dart';
import '../../golden_fonts/manifest_font_source.dart';
import '../../golden_fonts/sdk_material_fonts.dart';
import '../../golden_fonts/sdk_roboto_font_source.dart';

/// Loads the real fonts before every golden test in this folder, so goldens
/// show readable text and icons. Tests elsewhere keep the test font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadFonts([
    ManifestFontSource(rootBundle),
    SdkRobotoFontSource(sdkMaterialFonts(Platform.environment)),
  ]);
  await testMain();
}
