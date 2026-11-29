<p align="center">
  <img src="https://raw.githubusercontent.com/rohit-chouhan/whatsapp/main/img/whatsapp-flutter-banner-v4.png" alt="WhatsApp Flutter Banner"/>
</p>

<h1 align="center">WhatsApp Flutter</h1>

<p align="center">
  A production-ready, pure Dart client for the <strong>WhatsApp Business Cloud API</strong>.
  Works in Flutter on every platform and in plain Dart servers.
</p>

<p align="center">
  <strong>Version 4.2.0</strong> · API <code>v27.0</code> · zero runtime dependencies
</p>

![Pub Likes](https://img.shields.io/pub/likes/whatsapp)
![Pub Points](https://img.shields.io/pub/points/whatsapp)
![Pub Monthly Downloads](https://img.shields.io/pub/dm/whatsapp)
![GitHub Issues](https://img.shields.io/github/issues/rohit-chouhan/whatsapp)
![GitHub PRs](https://img.shields.io/github/issues-pr/rohit-chouhan/whatsapp)
![GitHub Forks](https://img.shields.io/github/forks/rohit-chouhan/whatsapp)

[![Rohit Chouhan](https://user-images.githubusercontent.com/82075108/182797964-a92e0c59-b9ef-432d-92af-63b6475a4b1c.svg)](https://www.github.com/rohit-chouhan)
_[![Sponsor](https://user-images.githubusercontent.com/82075108/182797969-11208ddc-b84c-4618-8534-18388d24ac18.svg)](https://github.com/sponsors/rohit-chouhan)_

---

## Documentation

Full documentation lives at **[whatsapp-flutter.github.io](https://whatsapp-flutter.github.io)**.
Use the version selector to read the docs for **4.2.0**.

- [Getting Started](https://whatsapp-flutter.github.io/docs/getting-started)
- [Initialization](https://whatsapp-flutter.github.io/docs/initialization)
- [Method Usage](https://whatsapp-flutter.github.io/docs/method-usage)
- [Webhooks](https://whatsapp-flutter.github.io/docs/webhooks)
- [Return Methods](https://whatsapp-flutter.github.io/docs/return-methods)

---

## What's new in 4.2.0

- **Pure Dart, zero runtime dependencies.** `http` and `http_parser` were removed. The
  package uses `dart:io` on native platforms and the browser HTTP stack on the web.
- **WhatsApp Cloud API `v27.0`** by default, with `setVersion()` still available.
- **Webhook support** — verify `X-Hub-Signature-256`, handle the GET handshake, and parse
  messages, statuses, media, reactions, replies, Flow responses and errors.
- **Media download** — download media bytes by URL or media ID.
- **Full template components** — media headers, named body parameters, URL/quick-reply
  buttons and carousels through `sendTemplateMessage`.
- **Phone number details** — `getPhoneNumber()`.
- **Production hardening** — request timeouts, typed HTTP errors, `2xx` handling,
  correct resumable uploads, file/bytes/XFile uploads and better validation.

See the [changelog](CHANGELOG.md) for the complete list.

---

## Installation

```bash
flutter pub add whatsapp
# or, in a plain Dart project:
dart pub add whatsapp
```

```yaml
dependencies:
  whatsapp: ^4.2.0
```

No additional runtime packages are installed. The package supports Dart 3 and Flutter 3.

---

## Quick start

```dart
import 'package:whatsapp/whatsapp.dart';

const accessToken = 'YOUR_ACCESS_TOKEN';
const fromNumberId = 'YOUR_PHONE_NUMBER_ID';

final whatsapp = WhatsApp(accessToken, fromNumberId);

try {
  final message = await whatsapp.sendMessage(
    phoneNumber: 'RECIPIENT_NUMBER',
    text: 'Hello from WhatsApp Flutter 4.2.0',
    previewUrl: true,
  );

  print('Message ID: ${message.getMessageId()}');
  print('Recipient: ${message.getContactId()}');
  print('Raw response: ${message.getFullResponse()}');
} on WhatsAppException catch (error) {
  print('HTTP: ${error.statusCode}');
  print('Code: ${error.errorCode}');
  print('Message: ${error.message}');
  print('Trace: ${error.fbtraceId}');
} on NetworkException catch (error) {
  print('Could not reach the API: ${error.message}');
}
```

> **Keep the access token secret.** Sending messages directly from a mobile or web client
> exposes the token. For production apps, proxy API calls through your backend. Browser
> builds are also subject to the Graph API's CORS policy.

---

## Supported platforms

| Platform | Status | HTTP implementation |
| --- | --- | --- |
| Android | ✅ | `dart:io` |
| iOS | ✅ | `dart:io` |
| macOS | ✅ | `dart:io` |
| Windows | ✅ | `dart:io` |
| Linux | ✅ | `dart:io` |
| Flutter web (JavaScript) | ✅ | browser `XMLHttpRequest` |
| Dart server / CLI | ✅ | `dart:io` |
| Flutter web (WebAssembly) | Custom transport | inject an `HttpTransport` backed by `fetch` |

### Uploading files

`uploadMediaFile` accepts a `File`, an `XFile`, a native file path, `List<int>` or
`Uint8List`. On the web, pass bytes:

```dart
final uploaded = await whatsapp.uploadMediaFile(
  file: bytes, // Uint8List or List<int>
  fileType: 'image/png',
);
```

---

## Common usage

### Service-specific getters

Every API area is available as a dedicated, lazily-created service:

```dart
await whatsapp.textService.sendMessage('15551234567', 'Hello', false);
await whatsapp.mediaService.getMedia('MEDIA_ID');
await whatsapp.templateService.sendTemplate(
  '15551234567',
  'welcome',
  'en_US',
  [
    {'type': 'text', 'text': 'Rohit'},
  ],
);
```

Available getters: `textService`, `imageService`, `audioService`, `documentService`,
`videoService`, `stickerService`, `reactionService`, `locationService`,
`interactiveService`, `contactService`, `mediaService`, `accountService`,
`businessService`, `phoneService`, `registrationService`, `replyService`,
`templateService`, `customService`, `flowService`, `catalogService`, `statusService`
and `resumableService`.

### Templates with media headers and buttons

```dart
await whatsapp.sendTemplateMessage(
  phoneNumber: '15551234567',
  template: 'order_update',
  language: 'en_US',
  components: [
    {
      'type': 'header',
      'parameters': [
        {
          'type': 'image',
          'image': {'id': 'MEDIA_ID'},
        },
      ],
    },
    {
      'type': 'body',
      'parameters': [
        {'type': 'text', 'text': 'Rohit'},
        {'type': 'text', 'text': 'ORD-1042'},
      ],
    },
    {
      'type': 'button',
      'sub_type': 'url',
      'index': 0,
      'parameters': [
        {'type': 'text', 'text': 'tracking-id'},
      ],
    },
  ],
);
```

### Downloading media

Media URLs expire after five minutes. Ask for a fresh URL and download in one call:

```dart
final file = await whatsapp.downloadMediaById(mediaId: 'MEDIA_ID');

if (file.isSuccess()) {
  final bytes = file.getBytes();
  final mimeType = file.getMimeType();
  final fileName = file.getFileName();
  // Save the bytes with your storage layer.
}
```

### Typing indicators and read receipts

```dart
await whatsapp.markAsRead(messageId: 'wamid.FROM_WEBHOOK');
await whatsapp.sendTypingIndicator(messageId: 'wamid.FROM_WEBHOOK');
```

A typing indicator is dismissed when you reply or after 25 seconds.

### Phone number details

```dart
final number = await whatsapp.getPhoneNumber();
print(number.getDisplayPhoneNumber());
print(number.getQualityRating());
print(number.getVerifiedName());
```

---

## Webhooks

The package verifies Meta's `X-Hub-Signature-256` signature and parses the payload
without any external crypto dependency.

```dart
import 'dart:convert';
import 'package:whatsapp/whatsapp.dart';

// In your HTTP handler (Shelf, Dart Frog, Cloud Functions, etc.):
final rawBody = request.body; // keep the exact bytes/string Meta sent
final signature = request.headers['x-hub-signature-256'] ?? '';

final valid = WhatsAppWebhook.isValidSignature(
  payload: rawBody,
  signature: signature,
  appSecret: 'YOUR_APP_SECRET',
);

if (!valid) {
  return Response(statusCode: 403);
}

final webhook = WhatsAppWebhook.fromJson(
  jsonDecode(rawBody) as Map<String, dynamic>,
);

for (final message in webhook.messages) {
  print('From: ${message.from}');
  print('Text: ${message.text}');
  print('Media ID: ${message.mediaId}');
  print('Reply ID: ${message.replyId}');
}

for (final status in webhook.statuses) {
  print('${status.id} -> ${status.status}');
}
```

The GET verification handshake is handled with:

```dart
final challenge = WhatsAppWebhook.verifyHandshake(
  mode: query['hub.mode'] ?? '',
  token: query['hub.verify_token'] ?? '',
  challenge: query['hub.challenge'] ?? '',
  verifyToken: 'YOUR_VERIFY_TOKEN',
);
```

If `challenge` is not `null`, respond with HTTP 200 and the challenge as plain text.

---

## Configuration

### API version

```dart
whatsapp.setVersion('v27.0');
```

### Timeouts and custom transport

```dart
final request = Request(
  requestTimeout: const Duration(seconds: 30),
  uploadTimeout: const Duration(minutes: 5),
  // Useful for tests, proxies or logging:
  // transport: MyHttpTransport(),
);

final whatsapp = WhatsApp(accessToken, fromNumberId, request);
```

Implement `HttpTransport` to integrate a proxy, retries, request logging or a platform
without a bundled transport.

---

## Error handling

All network and API failures are typed:

| Exception | When |
| --- | --- |
| `WhatsAppAuthenticationException` | 401/403 or Graph error code 190 |
| `WhatsAppValidationException` | Invalid parameters (4xx) |
| `WhatsAppRateLimitException` | 429 or known rate-limit codes |
| `WhatsAppServerException` | 5xx from Meta |
| `WhatsAppException` | Other API errors; includes `statusCode`, `errorCode`, `errorSubcode`, `fbtraceId` and `details` |
| `NetworkException` | DNS, socket, TLS, timeout or browser CORS failure |
| `JsonFormatException` | The API returned an unexpected body |

---

## Testing

```bash
dart pub get
dart test                 # unit tests; live API tests are skipped
dart analyze
dart format --output=none --set-exit-if-changed lib test tool
```

Live tests are opt-in and read credentials from `.env`:

```bash
cp .env.example .env       # add ACCESS_TOKEN, PHONE_NUMBER_ID, RECEIPT_NUMBER
RUN_INTEGRATION=true dart test test/integration
```

The test suite is split by feature under `test/unit` and `test/integration`.

---

## Contributors

[![chouhan-rahul](https://user-images.githubusercontent.com/82075108/193220114-cd307ff4-9176-448c-9be6-e8bdee70206d.svg)](https://github.com/chouhan-rahul)

Found a bug or have an idea? Open an issue or a pull request.

---

## License

> Copyright © 2022 **[Rohit Chouhan](https://rohitchouhan.com)**. Licensed under the
> _[MIT License](https://github.com/rohit-chouhan/whatsapp/blob/main/LICENSE)_.
