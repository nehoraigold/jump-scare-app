import 'dart:convert';

/// Raw `/movies` payloads shared by every reader and decoder test.
abstract final class MoviePayloads {
  static const twoMoviesJson = [
    {
      'title': 'The Haunting',
      'director': 'Jane Doe',
      'year': '1999',
      'runtime': '1:30:00',
      'jumpScares': [
        {'time': '0:10:00', 'description': 'First', 'type': 'minor'},
        {'time': '1:05:30', 'description': 'Second', 'type': 'major'},
      ],
    },
    {'title': 'Quiet Film', 'director': 'John Roe', 'year': '2001'},
  ];

  static List<int> get twoMovies => encode(twoMoviesJson);

  static List<int> get emptyList => utf8.encode('[]');

  static List<int> encode(Object? json) => utf8.encode(jsonEncode(json));

  static List<int> _scareWithTime(String time) => encode([
    {
      'title': 'Bad time',
      'jumpScares': [
        {'time': time},
      ],
    },
  ]);

  static List<int> _movieWithRuntime(Object runtime) => encode([
    {'title': 'Bad runtime', 'runtime': runtime},
  ]);

  /// Each value must decode to a data failure.
  static final malformed = <String, List<int>>{
    'not JSON': utf8.encode('{oops'),
    'empty file': const [],
    'invalid UTF-8': const [0xFF, 0xFE],
    'top-level object': encode({'title': 'Not a list'}),
    'movie without title': encode([
      {'director': 'Nobody'},
    ]),
    'jumpScares not an array': encode([
      {'title': 'Odd', 'jumpScares': 'soon'},
    ]),
    'time "1:2"': _scareWithTime('1:2'),
    'time "abc"': _scareWithTime('abc'),
    'negative time': _scareWithTime('-0:01:00'),
    'runtime "1:35"': _movieWithRuntime('1:35'),
    'runtime 95': _movieWithRuntime(95),
    'runtime "0:00:00"': _movieWithRuntime('0:00:00'),
  };
}
