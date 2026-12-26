// Every library in lib/ is imported only so `flutter test --coverage` reports
// untested files with 0 hits instead of leaving them out of the total.
// ignore_for_file: unused_import

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/app/jump_scare_app.dart';
import 'package:jump_scare_app/app/movie_reader_factory.dart';
import 'package:jump_scare_app/application/haptic_check_controller.dart';
import 'package:jump_scare_app/application/haptic_check_status.dart';
import 'package:jump_scare_app/application/movie_list_controller.dart';
import 'package:jump_scare_app/application/movie_list_state.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/application/playback_status.dart';
import 'package:jump_scare_app/data/backend_uri.dart';
import 'package:jump_scare_app/data/bundled_movie_reader.dart';
import 'package:jump_scare_app/data/clock_time.dart';
import 'package:jump_scare_app/data/haptic_jump_scare_alert.dart';
import 'package:jump_scare_app/data/haptic_tap_feedback.dart';
import 'package:jump_scare_app/data/http_movie_reader.dart';
import 'package:jump_scare_app/data/json_field.dart';
import 'package:jump_scare_app/data/jump_scare_json_decoder.dart';
import 'package:jump_scare_app/data/movie_json_decoder.dart';
import 'package:jump_scare_app/data/movie_payload_decoder.dart';
import 'package:jump_scare_app/data/platform_haptic_device.dart';
import 'package:jump_scare_app/data/report_haptic_failure.dart';
import 'package:jump_scare_app/data/timer_playback_clock.dart';
import 'package:jump_scare_app/domain/haptic_device.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_alert.dart';
import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/jump_scare_tally.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/movie_end.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';
import 'package:jump_scare_app/domain/movies_matching_title.dart';
import 'package:jump_scare_app/domain/playback_clock.dart';
import 'package:jump_scare_app/domain/playback_range.dart';
import 'package:jump_scare_app/domain/progress_span.dart';
import 'package:jump_scare_app/domain/scare_countdown.dart';
import 'package:jump_scare_app/domain/tap_feedback.dart';
import 'package:jump_scare_app/main.dart';
import 'package:jump_scare_app/ui/app_name.dart';
import 'package:jump_scare_app/ui/app_shell.dart';
import 'package:jump_scare_app/ui/components/adjust_time_button.dart';
import 'package:jump_scare_app/ui/components/adjust_time_row.dart';
import 'package:jump_scare_app/ui/components/app_header.dart';
import 'package:jump_scare_app/ui/components/caps_heading.dart';
import 'package:jump_scare_app/ui/components/caps_text.dart';
import 'package:jump_scare_app/ui/components/haptic_status_card.dart';
import 'package:jump_scare_app/ui/components/haptic_status_message.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/components/jump_scare_type_style.dart';
import 'package:jump_scare_app/ui/components/movie_card.dart';
import 'package:jump_scare_app/ui/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/ui/components/movie_load_error_view.dart';
import 'package:jump_scare_app/ui/components/movie_search_field.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/components/playback_progress.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/components/scare_countdown_hero.dart';
import 'package:jump_scare_app/ui/components/scare_summary.dart';
import 'package:jump_scare_app/ui/components/secondary_action_button.dart';
import 'package:jump_scare_app/ui/components/section_heading.dart';
import 'package:jump_scare_app/ui/components/status_view.dart';
import 'package:jump_scare_app/ui/formatting/describe_duration.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:jump_scare_app/ui/formatting/format_scare_count.dart';
import 'package:jump_scare_app/ui/formatting/movie_load_failure_message.dart';
import 'package:jump_scare_app/ui/navigation/app_destination.dart';
import 'package:jump_scare_app/ui/navigation/app_destinations.dart';
import 'package:jump_scare_app/ui/navigation/movie_route.dart';
import 'package:jump_scare_app/ui/navigation/ready_route.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/screens/main_screen.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:jump_scare_app/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:jump_scare_app/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:jump_scare_app/ui/screens/movie_screen/movie_title_row.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:jump_scare_app/ui/screens/ready_screen.dart';
import 'package:jump_scare_app/ui/theme/app_color_scheme.dart';
import 'package:jump_scare_app/ui/theme/app_colors.dart';
import 'package:jump_scare_app/ui/theme/app_motion.dart';
import 'package:jump_scare_app/ui/theme/app_navigation_bar_theme.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';

import '../../tool/coverage/coverage_config.dart';
import '../../tool/coverage/coverage_import_drift.dart';

const _thisFile = 'test/tooling/coverage_imports_test.dart';
final _packageImport = RegExp(r"^import 'package:jump_scare_app/(.+)';$");

Set<String> _libFiles() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.path.replaceAll(r'\', '/').substring('lib/'.length))
        .toSet();

Set<String> _importedFiles() =>
    File(_thisFile)
        .readAsLinesSync()
        .map((line) => _packageImport.firstMatch(line.trim())?.group(1))
        .whereType<String>()
        .toSet();

void main() {
  test('AC-7: this file imports every measured file in lib/', () {
    final drift = CoverageImportDrift(
      libFiles: _libFiles(),
      importedFiles: _importedFiles(),
      excluded: excludedFromCoverage,
    );

    expect(drift.problems, isEmpty, reason: drift.problems.join('\n'));
  });
}
