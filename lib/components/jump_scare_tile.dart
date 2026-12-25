// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';

class JumpScareTile extends StatefulWidget {
  final JumpScare jumpScare;

  const JumpScareTile(this.jumpScare, {super.key});

  @override
  State<JumpScareTile> createState() => _JumpScareTileState();
}

class _JumpScareTileState extends State<JumpScareTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    String type = widget.jumpScare.type.name;
    String timestamp = formatDuration(widget.jumpScare.time);
    return ExpansionTile(
        title: Text("$timestamp ($type)"),
        onExpansionChanged: (value) => setState(() {
              _isExpanded = value;
            }),
        trailing: Icon(
          _isExpanded ? Icons.arrow_drop_up_sharp : Icons.arrow_drop_down_sharp,
        ),
        children: <Widget>[
          ListTile(
            title: Text(widget.jumpScare.description),
          )
        ]);
  }
}
