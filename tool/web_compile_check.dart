import 'package:whatsapp/whatsapp.dart';

/// Smoke test used by CI to prove the package compiles for the web target.
void main() {
  final whatsapp = WhatsApp('token', 'phone-number-id');
  whatsapp.setVersion('v27.0');
  whatsapp.getAutoFileType(filePath: 'sample.png');
  whatsapp.request.url;
}
