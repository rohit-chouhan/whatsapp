import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// A file part of a `multipart/form-data` request.
class MultipartFilePart {
  /// Creates a file part.
  const MultipartFilePart({
    required this.field,
    required this.bytes,
    required this.filename,
    required this.contentType,
  });

  /// Form field name.
  final String field;

  /// File contents.
  final List<int> bytes;

  /// File name sent to the server.
  final String filename;

  /// MIME type of the file.
  final String contentType;
}

/// Generates a random boundary for a multipart request.
String generateMultipartBoundary() {
  final random = Random.secure();
  final suffix = List<String>.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  return '----WhatsAppFlutterBoundary$suffix';
}

/// Builds a `multipart/form-data` body.
Uint8List buildMultipartBody({
  required String boundary,
  Map<String, String> fields = const {},
  required List<MultipartFilePart> files,
}) {
  final builder = BytesBuilder(copy: false);
  final newline = utf8.encode('\r\n');

  for (final entry in fields.entries) {
    builder.add(
      utf8.encode(
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="${_escape(entry.key)}"\r\n'
        '\r\n'
        '${entry.value}\r\n',
      ),
    );
  }

  for (final file in files) {
    builder.add(
      utf8.encode(
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="${_escape(file.field)}"; '
        'filename="${_escape(file.filename)}"\r\n'
        'Content-Type: ${file.contentType}\r\n'
        '\r\n',
      ),
    );
    builder.add(file.bytes);
    builder.add(newline);
  }

  builder.add(utf8.encode('--$boundary--\r\n'));
  return builder.takeBytes();
}

String _escape(String value) => value
    .replaceAll('\\', '\\\\')
    .replaceAll('"', '\\"')
    .replaceAll('\r', '')
    .replaceAll('\n', '');
