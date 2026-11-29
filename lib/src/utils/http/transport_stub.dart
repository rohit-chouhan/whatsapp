import 'transport_base.dart';

/// Creates a transport for platforms that are neither `dart:io` nor web.
///
/// Importing the package still works; requests fail with a clear error if a
/// platform without a transport implementation is used.
HttpTransport createHttpTransport() => UnsupportedHttpTransport();

/// A transport used on platforms without a supported HTTP implementation.
class UnsupportedHttpTransport implements HttpTransport {
  @override
  Future<WhatsAppHttpResponse> send(WhatsAppHttpRequest request) {
    throw const HttpTransportException(
      'No HTTP transport is available on this platform. Provide a custom '
      'HttpTransport through Request(transport: ...).',
    );
  }
}
