import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// A rounded, bordered card with a shadow that floats above the content
/// behind it, tappable anywhere, with the pressed state clipped to its shape.
class FloatingSurface extends StatelessWidget {
  const FloatingSurface({required this.child, required this.onTap, super.key});

  static final _radius = BorderRadius.circular(AppRadius.card);

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: AppElevation.floatingShadow,
      ),
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: scheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          enableFeedback: false,
          splashFactory: NoSplash.splashFactory,
          highlightColor: scheme.surfaceContainerHighest,
          child: child,
        ),
      ),
    );
  }
}
