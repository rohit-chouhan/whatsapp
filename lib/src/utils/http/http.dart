import 'transport_base.dart';
import 'transport_stub.dart'
    if (dart.library.io) 'transport_io.dart'
    if (dart.library.html) 'transport_web.dart' as implementation;

export 'transport_base.dart';

/// Creates the default HTTP transport for the current platform.
///
/// Use `dart:io` on native platforms and a browser transport on the web. It is
/// exposed so applications can wrap it with logging or proxy support.
HttpTransport createHttpTransport() => implementation.createHttpTransport();
