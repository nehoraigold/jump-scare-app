import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../application/playback_rig.dart';
import '../../fakes/scare_at.dart';

/// Pumps [PlaybackComponent] alone, at a chosen viewport width and text
/// scale, inside the same screen padding that `MovieScreen` uses.
class PlaybackPanelHarness {
  final rig = PlaybackRig(movieWithScaresAt('Movie A', [seconds(5)]));

  PlaybackController get controller => rig.controller;

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = Size(width, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(AppSpacing.screenEdge),
              child: PlaybackComponent(),
            ),
          ),
        ),
      ),
    );
  }

  /// The decorated timer panel, found by its rounded corners.
  static final Finder panel = find.descendant(
    of: find.byType(PlaybackComponent),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).borderRadius ==
              BorderRadius.circular(AppRadius.card),
    ),
  );

  /// The color of the circle behind the play/pause icon. Only a circle painted
  /// inside [panel] counts, because the panel's opaque background covers
  /// anything painted beneath it.
  static Color? toggleCircleColor(WidgetTester tester) => tester
      .widget<Material>(
        find.descendant(
          of: panel,
          matching: find.descendant(
            of: find.byType(IconButton),
            matching: find.byType(Material),
          ),
        ),
      )
      .color;

  /// The color the play/pause [icon] is drawn in.
  static Color? toggleIconColor(WidgetTester tester, IconData icon) => tester
      .widget<RichText>(
        find.descendant(of: find.byIcon(icon), matching: find.byType(RichText)),
      )
      .text
      .style
      ?.color;

  static Finder countdown(String shown) => find.descendant(
    of: find.byType(PlaybackComponent),
    matching: find.text(shown),
  );

  /// The width left for the panel in a [viewportWidth] viewport, after the
  /// screen padding on each side.
  static double roomAt(double viewportWidth) =>
      viewportWidth - 2 * AppSpacing.screenEdge;

  /// Whether the countdown text was laid out as a single line.
  static bool isOneLine(WidgetTester tester, String shown) {
    final paragraph = tester.renderObject<RenderParagraph>(countdown(shown));
    final oneLineHeight = paragraph.getMinIntrinsicHeight(double.infinity);
    return paragraph.size.height == oneLineHeight;
  }

  /// Whether the countdown is drawn at its laid-out size, not shrunk.
  static bool isUnscaled(WidgetTester tester, String shown) =>
      tester.getRect(countdown(shown)).size == tester.getSize(countdown(shown));
}
