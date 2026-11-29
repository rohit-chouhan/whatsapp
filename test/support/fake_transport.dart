import 'dart:convert';
import 'dart:typed_data';

import 'package:whatsapp/whatsapp.dart';

/// An in-memory [HttpTransport] used by the unit tests.
class FakeTransport implements HttpTransport {
  final List<WhatsAppHttpRequest> requests = <WhatsAppHttpRequest>[];
  final List<WhatsAppHttpResponse> _responses = <WhatsAppHttpResponse>[];

  /// When set, the next request throws this error.
  Object? error;

  WhatsAppHttpRequest get lastRequest => requests.last;

  Map<String, dynamic> get lastBodyJson {
    final body = lastRequest.body;
    if (body == null) {
      throw StateError('The last request did not have a body.');
    }
    return jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
  }

  String get lastBodyText {
    final body = lastRequest.body;
    if (body == null) {
      throw StateError('The last request did not have a body.');
    }
    return utf8.decode(body, allowMalformed: true);
  }

  void enqueue(WhatsAppHttpResponse response) => _responses.add(response);

  void enqueueJson(Object body, {int statusCode = 200}) {
    enqueue(jsonResponse(body, statusCode: statusCode));
  }

  void enqueueBytes(
    List<int> bytes, {
    int statusCode = 200,
    String contentType = 'application/octet-stream',
  }) {
    enqueue(
        bytesResponse(bytes, statusCode: statusCode, contentType: contentType));
  }

  @override
  Future<WhatsAppHttpResponse> send(WhatsAppHttpRequest request) async {
    requests.add(request);
    if (error != null) {
      throw error!;
    }
    if (_responses.isEmpty) {
      throw StateError(
        'No response queued for ${request.method} ${request.uri}.',
      );
    }
    return _responses.removeAt(0);
  }
}

/// Creates a JSON response.
WhatsAppHttpResponse jsonResponse(
  Object body, {
  int statusCode = 200,
  Map<String, List<String>>? headers,
}) {
  return WhatsAppHttpResponse(
    statusCode: statusCode,
    bodyBytes: Uint8List.fromList(utf8.encode(jsonEncode(body))),
    headers: headers ??
        const {
          'content-type': ['application/json'],
        },
  );
}

/// Creates a raw text response.
WhatsAppHttpResponse textResponse(
  String body, {
  int statusCode = 200,
  String contentType = 'text/plain',
}) {
  return WhatsAppHttpResponse(
    statusCode: statusCode,
    bodyBytes: Uint8List.fromList(utf8.encode(body)),
    headers: {
      'content-type': [contentType],
    },
  );
}

/// Creates a binary response.
WhatsAppHttpResponse bytesResponse(
  List<int> bytes, {
  int statusCode = 200,
  String contentType = 'application/octet-stream',
}) {
  return WhatsAppHttpResponse(
    statusCode: statusCode,
    bodyBytes: Uint8List.fromList(bytes),
    headers: {
      'content-type': [contentType],
    },
  );
}

/// A [WhatsApp] client wired to a [FakeTransport].
class ApiHarness {
  ApiHarness._(this.whatsapp, this.transport);

  factory ApiHarness({
    String accessToken = 'test-token',
    String phoneNumberId = 'phone-number-id',
  }) {
    final transport = FakeTransport();
    return ApiHarness._(
      WhatsApp(
        accessToken,
        phoneNumberId,
        Request(transport: transport),
      ),
      transport,
    );
  }

  final WhatsApp whatsapp;
  final FakeTransport transport;

  WhatsAppHttpRequest get lastRequest => transport.lastRequest;
  Map<String, dynamic> get lastBody => transport.lastBodyJson;
  String get lastBodyText => transport.lastBodyText;

  void respondJson(Object body, {int statusCode = 200}) =>
      transport.enqueueJson(body, statusCode: statusCode);

  void respondBytes(
    List<int> bytes, {
    int statusCode = 200,
    String contentType = 'application/octet-stream',
  }) =>
      transport.enqueueBytes(
        bytes,
        statusCode: statusCode,
        contentType: contentType,
      );
}
