// The package supports Flutter web (JavaScript). `dart:html` is still the
// dependency-free way to issue requests from a web build.
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import 'transport_base.dart';

/// Creates the browser transport.
HttpTransport createHttpTransport() => BrowserHttpTransport();

/// Transport backed by `XMLHttpRequest` from `dart:html`.
class BrowserHttpTransport implements HttpTransport {
  @override
  Future<WhatsAppHttpResponse> send(WhatsAppHttpRequest request) {
    final completer = Completer<WhatsAppHttpResponse>();
    final xhr = html.HttpRequest();
    Timer? timer;

    void completeError(String message, [Object? cause]) {
      if (completer.isCompleted) {
        return;
      }
      timer?.cancel();
      completer.completeError(HttpTransportException(message, cause));
    }

    xhr.open(request.method, request.uri.toString());
    xhr.responseType = 'arraybuffer';
    request.headers.forEach(xhr.setRequestHeader);

    xhr.onLoad.listen((_) {
      if (completer.isCompleted) {
        return;
      }
      timer?.cancel();
      final status = xhr.status ?? 0;
      if (status == 0) {
        completeError(
          'Browser blocked the request to ${request.uri} (CORS or network '
          'error).',
        );
        return;
      }
      final buffer = xhr.response as ByteBuffer?;
      completer.complete(
        WhatsAppHttpResponse(
          statusCode: status,
          bodyBytes: buffer == null ? Uint8List(0) : buffer.asUint8List(),
          headers: _parseHeaders(xhr.getAllResponseHeaders()),
        ),
      );
    });

    xhr.onError.listen((_) {
      completeError('Network error while contacting ${request.uri}');
    });

    timer = Timer(request.timeout, () {
      xhr.abort();
      completeError(
        'Request timed out after ${request.timeout.inSeconds}s: '
        '${request.method} ${request.uri}',
      );
    });

    final body = request.body;
    if (body == null) {
      xhr.send();
    } else {
      // Copy so the whole buffer contains exactly the request body.
      xhr.send(Uint8List.fromList(body).buffer);
    }

    return completer.future;
  }

  Map<String, List<String>> _parseHeaders(String? rawHeaders) {
    final headers = <String, List<String>>{};
    if (rawHeaders == null) {
      return headers;
    }

    for (final line in rawHeaders.split('\n')) {
      final separator = line.indexOf(':');
      if (separator <= 0) {
        continue;
      }
      final name = line.substring(0, separator).trim().toLowerCase();
      final value = line.substring(separator + 1).trim();
      if (name.isEmpty) {
        continue;
      }
      headers.putIfAbsent(name, () => <String>[]).add(value);
    }
    return headers;
  }
}
