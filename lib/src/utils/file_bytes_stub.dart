import 'dart:typed_data';

/// Reads a file by path.
///
/// File paths are not available on the web. Pass the bytes instead.
Future<Uint8List> readBytesFromPath(String path) {
  throw UnsupportedError(
    'Reading a file by path is not supported on this platform. '
    'Pass the file bytes (List<int> or Uint8List) instead.',
  );
}
