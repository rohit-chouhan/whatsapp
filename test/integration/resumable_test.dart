import 'dart:io';

import 'package:test/test.dart';

import 'integration_config.dart';

void main() {
  final config = IntegrationConfig.load();
  final file = File('sample_files/resumable-sample.png');

  group('Live resumable uploads', () {
    test('create and upload a resumable file', () async {
      final result = await config.whatsapp.createUploadResumableFile(
        fileLength: file.lengthSync(),
        file: file,
        fileType: 'image/png',
        fileName: 'resumable-sample.png',
      );

      expect(result.isSuccess(), isTrue);
      // The upload step returns the upload hash and offset; the session ID is
      // only returned when the session is created.
      expect(result.getH(), isNotEmpty);
    });
  }, skip: config.skipReason);
}
