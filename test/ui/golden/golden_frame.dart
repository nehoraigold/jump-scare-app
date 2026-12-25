import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts [child] in a [MaterialApp] with the real [AppTheme], no debug banner,
/// inside a [Scaffold], at [textScale].
class GoldenFrame extends StatelessWidget {
  const GoldenFrame(this.child, {this.textScale = 1.0, super.key});

  final Widget child;
  final double textScale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    ),
  );
}
