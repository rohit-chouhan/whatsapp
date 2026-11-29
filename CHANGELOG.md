## 4.2.0

### Zero runtime dependencies
- Removed `http` and `http_parser`. The request layer is now pure Dart, using `dart:io`
  on native platforms and the browser HTTP stack on the web.
- Removed the Flutter SDK dependency so the package works in Flutter apps and plain Dart
  servers. Uploads accept `File`, `XFile`, native paths, `Uint8List` and `List<int>`.

### WhatsApp Cloud API
- Default Graph API version is now `v27.0`.
- Added typed **webhook** support: `WhatsAppWebhook`, `X-Hub-Signature-256` verification
  with a built-in HMAC-SHA256 implementation, the GET handshake, and typed parsing for
  messages, statuses, contacts, media, reactions, reply buttons, Flow responses and errors.
- Added **media downloads** (`downloadMedia`, `downloadMediaById`) with bytes and MIME
  type accessors.
- Added **phone number details** (`getPhoneNumber`).
- Added `sendTemplateMessage` for media headers, named body parameters, buttons and
  carousels. Existing `sendTemplate` behavior is unchanged.
- Added service-specific getters such as `textService`, `mediaService` and
  `templateService`, plus a public `request` getter.
- Added `Reply` helpers for stickers, locations, reactions and templates.

### Reliability and fixes
- Requests accept any `2xx` response instead of only HTTP 200.
- Added configurable request and upload timeouts and an injectable `HttpTransport`.
- Added typed authentication, validation, rate-limit and server exceptions, including
  error subcodes and `fbtrace_id`.
- Fixed resumable uploads to send the raw file bytes with `file_offset` and
  `application/octet-stream` instead of a multipart body.
- Fixed `register()` ignoring `dataLocalizationRegion`, and added string PIN variants so
  leading zeros are preserved.
- Fixed `requestCode` / `verifyCode` to use the documented query/JSON request formats.
- Fixed `sendCatalogMessage` ignoring `headerText`.
- Fixed `Reply.text(previewUrl: true)` throwing a type error.
- Fixed webhook payload parsing for the `entry` key and `contacts` getter.
- Fixed `getBusinessProfile` for both `data` list and map responses, and improved media
  file-size parsing.
- Fixed MIME detection for URLs with query strings and `document/pdf`-style inputs.
- Trimmed recipient numbers and added validation for required identifiers and PINs.
- `WhatsAppResponse.isSuccess()` now accepts `{"success": true}` responses used by
  verification and registration endpoints.

### Tests and tooling
- Split tests by feature: request, text, media messages, interactive, templates, account,
  business/phone, media API, resumable, responses, exceptions, webhooks, reply model and
  client.
- Live API tests are opt-in (`RUN_INTEGRATION=true`), separate by feature, and no longer
  run during normal `dart test`.
- Added GitHub Actions for formatting, analysis, unit tests on Linux/macOS/Windows, web
  compilation and pub.dev publishing, plus Dependabot.
- Added `.pubignore` so `.env`, tests and development files are never published.
- Updated README, GEMINI.md and the documentation site for 4.2.0.

### Notes
- The public `WhatsApp` methods and their parameters are unchanged. Advanced code that
  used the internal `Request` methods now receives `WhatsAppHttpResponse` instead of
  `package:http`'s `Response`.

## 4.0.1

- Upgraded API version to `v25.0`
- Massively refactored 15 service classes to extend `BaseService`, reducing duplicated exception handling and improving module cohesion.
- Fixed `updateBusinessProfile` missing `address` field mapping.
- Fixed `Failed to parse header value` by trimming trailing whitespaces in tokens.
- Fixed outdated code in package example and `README.md`.

## 4.0.0

- **BREAKING CHANGES**:
  - Renamed `replay` methods to `reply` for consistency.
  - Added support for `web` platforms.
- Performance optimized — now runs up to 3x faster than the previous version.
- Fixed issues with sending contact details.
- Updated to WhatsApp Business API v23.0 (latest stable release).
- Added support for Flow messages (interactive flows).
- Added Catalog and Product message support for e-commerce.
- Added Typing Indicator.
- Added User Blocking and Unblocking features.
- Added Resumable Upload Session
- Improved error handling with dedicated exception classes.
- Updated dependencies to the latest versions.
- Enhanced type safety with stronger type annotations.
- Fixed various bugs and typos across the codebase.
- Improved documentation and overall code organization.

## 3.0.0

- Comprehensive documentation is now available at [whatsapp-flutter.github.io](https://whatsapp-flutter.github.io)
- setup method removed, now you can defined using constructor.
- The entire library has been refactored for improved performance and maintainability.
- Updated to support the latest version of the WhatsApp Graph API.
- New methods have been added to enhance functionality.
- Users now have the ability to change the API version.
- Multiple bug fixes have been implemented to ensure a smoother experience.

## 2.0.0

- Action Button Message
- Upload media files
- Delete media files
- Retrieve media url
- Update Whatsapp business profile
- Two Step Verification

## 1.1.1

- New services
  - Embed the Signup Flow
    - Get Id of Shared WABAs
    - Get List of Shared WABAs

## 1.0.9 + 1.1.0

- other bugs fixed
- New services
  - Register a phone number
  - De-register a phone number

## 1.0.8

- Mentioned services removed and implemented to messagesMediaByLink()
  - ~~messagesImageByLink~~
  - ~~messagesVideoByLink~~
- New services
  - Replay by Media
  - Replay by Media (url)

## 1.0.7

- WhatsApp Business API updated from v13.0 to v14.0
- Bugfixed
- Documentation updated
- Preview url fixed
- New services added
  - Send image
  - Send video
  - Reply to message
  - React to message
- readme updated

## 1.0.5

- readme updated

## 1.0.4

- example updated

## 1.0.3

- properties updated
- bug fixed

## 1.0.2

- bug fixed

## 1.0.1

- readme updated

## 1.0.0

- intial release
