import 'package:material_ui/material_ui.dart';

/// One state of a status card: an icon and the words that carry its meaning.
/// A warning draws both in the error color.
class StatusMessage {
  const StatusMessage(this.icon, this.text, {this.isWarning = false});

  final IconData icon;
  final String text;
  final bool isWarning;
}
