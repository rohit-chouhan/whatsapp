import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'transport_base.dart';

/// Creates the native `dart:io` transport.
HttpTransport createHttpTransport() => IoHttpTransport();

/// Transport backed by [HttpClient] from `dart:io`.
class IoHttpTransport implements HttpTransport {
  @override
  Future<WhatsAppHttpResponse> send(WhatsAppHttpRequest request) async {
    final client = HttpClient()..connectionTimeout = request.timeout;

    try {
      final httpRequest = await client
          .openUrl(request.method, request.uri)
          .timeout(request.timeout);
      httpRequest.followRedirects = true;
      request.headers.forEach(httpRequest.headers.set);

      final body = request.body;
      if (body != null) {
        httpRequest.contentLength = body.length;
        httpRequest.add(body);
      }

      final httpResponse = await httpRequest.close().timeout(request.timeout);
      final builder = BytesBuilder(copy: false);
      await for (final chunk in httpResponse.timeout(request.timeout)) {
        builder.add(chunk);
      }

      final headers = <String, List<String>>{};
      httpResponse.headers.forEach((name, values) {
        headers[name.toLowerCase()] = values;
      });

      return WhatsAppHttpResponse(
        statusCode: httpResponse.statusCode,
        bodyBytes: builder.takeBytes(),
        headers: headers,
      );
    } on TimeoutException catch (error) {
      throw HttpTransportException(
        'Request timed out after ${request.timeout.inSeconds}s: '
        '${request.method} ${request.uri}',
        error,
      );
    } on HandshakeException catch (error) {
      throw HttpTransportException(
        'TLS handshake failed for ${request.uri}',
        error,
      );
    } on SocketException catch (error) {
      throw HttpTransportException(
        'Network error: ${error.message}',
        error,
      );
    } on HttpException catch (error) {
      throw HttpTransportException(
        'HTTP transport error: ${error.message}',
        error,
      );
    } on IOException catch (error) {
      throw HttpTransportException(
        'I/O error while contacting ${request.uri}',
        error,
      );
    } finally {
      client.close(force: true);
    }
  }
}
