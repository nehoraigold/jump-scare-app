import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Serves assets from memory. A missing key throws [FlutterError], the way
/// `PlatformAssetBundle` does.
class FakeAssetBundle extends CachingAssetBundle {
  FakeAssetBundle([Map<String, List<int>> assets = const {}]) {
    assets.forEach(put);
  }

  final _assets = <String, ByteData>{};
  final loadedKeys = <String>[];
  Exception? _failure;

  void put(String key, List<int> bytes) =>
      putData(key, ByteData.sublistView(Uint8List.fromList(bytes)));

  void putData(String key, ByteData data) => _assets[key] = data;

  void failWith(Exception failure) => _failure = failure;

  @override
  Future<ByteData> load(String key) async {
    loadedKeys.add(key);
    final failure = _failure;
    if (failure != null) throw failure;
    final data = _assets[key];
    if (data == null) throw FlutterError('Unable to load asset: "$key".');
    return data;
  }
}
