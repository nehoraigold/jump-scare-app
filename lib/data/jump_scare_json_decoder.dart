import 'package:jump_scare_app/data/json_field.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';

abstract final class JumpScareJsonDecoder {
  static final _timePattern = RegExp(r'^(\d+):(\d+):(\d+)$');

  static JumpScare decode(Object? json) => switch (json) {
    final Map<String, Object?> fields && {'time': final String time} =>
      JumpScare(
        time: _parseTime(time),
        description: JsonField.optionalString(fields, 'description') ?? '',
        type: _parseType(fields['type']),
      ),
    _ => throw const FormatException(
      'A jump scare must be an object with a string "time"',
    ),
  };

  static Duration _parseTime(String time) {
    final match = _timePattern.firstMatch(time);
    if (match == null) {
      throw FormatException('Jump scare time must be "h:mm:ss"', time);
    }
    return Duration(
      hours: int.parse(match[1]!),
      minutes: int.parse(match[2]!),
      seconds: int.parse(match[3]!),
    );
  }

  static JumpScareType _parseType(Object? type) => switch (type) {
    'major' => JumpScareType.major,
    'minor' => JumpScareType.minor,
    _ => JumpScareType.unknown,
  };
}
