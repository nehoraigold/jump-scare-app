import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/model/movie.dart';

void main() {
  group('JumpScare.fromJson', () {
    test('parses time, description and major type', () {
      final scare = JumpScare.fromJson({
        'time': '0:12:34',
        'description': 'Door slams',
        'type': 'major',
      });

      expect(scare.time, const Duration(minutes: 12, seconds: 34));
      expect(scare.description, 'Door slams');
      expect(scare.type, JumpScareType.major);
    });

    test('parses minor type', () {
      final scare = JumpScare.fromJson({'time': '0:00:01', 'type': 'minor'});

      expect(scare.type, JumpScareType.minor);
    });

    test('defaults to unknown type and empty description', () {
      final scare = JumpScare.fromJson({'time': '0:00:01', 'type': 'huge'});

      expect(scare.type, JumpScareType.unknown);
      expect(scare.description, '');
    });
  });

  group('Movie.fromJson', () {
    test('parses all fields and its jump scares in order', () {
      final movie = Movie.fromJson({
        'title': 'The Haunting',
        'director': 'Jane Doe',
        'year': '1999',
        'jumpScares': [
          {'time': '0:10:00', 'description': 'First', 'type': 'minor'},
          {'time': '1:05:30', 'description': 'Second', 'type': 'major'},
        ],
      });

      expect(movie.title, 'The Haunting');
      expect(movie.director, 'Jane Doe');
      expect(movie.year, '1999');
      expect(movie.jumpScares.map((s) => s.description), ['First', 'Second']);
      expect(
        movie.jumpScares.last.time,
        const Duration(hours: 1, minutes: 5, seconds: 30),
      );
    });

    test('allows missing optional fields and jump scares', () {
      final movie = Movie.fromJson({'title': 'Quiet Film'});

      expect(movie.title, 'Quiet Film');
      expect(movie.director, isNull);
      expect(movie.year, isNull);
      expect(movie.jumpScares, isEmpty);
    });
  });
}
