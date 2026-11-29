import 'dart:io';
import 'dart:typed_data';

/// Reads a file by path on native platforms.
Future<Uint8List> readBytesFromPath(String path) => File(path).readAsBytes();
