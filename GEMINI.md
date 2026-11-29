# WhatsApp Dart Package

## Core Guidelines

- Keep the package **pure Dart with zero runtime dependencies**. Do not add `http`,
  `http_parser`, `flutter` or crypto packages unless the project explicitly changes this
  rule.
- Use the latest stable Graph API version. The default lives in
  `lib/src/utils/request.dart` (`defaultGraphApiVersion`, currently `v27.0`).
- Preserve the public `WhatsApp` method names and parameters. Prefer adding new methods
  or optional parameters over changing existing signatures.
- The package must compile for native (`dart:io`) and web (`dart:html` JS) targets.
  Keep platform-specific code behind conditional imports.

## Project Architecture

```
lib/
  whatsapp.dart                  Public exports
  src/whatsapp.dart              WhatsApp client and service getters
  src/services/                  Feature services extending BaseService
  src/model/                     Reply helpers and webhook models
  src/utils/
    request.dart                 Graph API request layer
    exception.dart               Typed API/network errors
    http/                        Pure Dart HTTP transport (io/web/stub), multipart
    file_bytes.dart              Conditional file-path reading
    crypto/sha256.dart           SHA-256 + HMAC for webhook signatures
    response/                    Typed response objects
test/
  unit/                          One suite per feature (no network)
  integration/                   Live API tests, skipped unless RUN_INTEGRATION=true
  support/                       Fake transport, harness and fixtures
tool/web_compile_check.dart      CI web compilation smoke test
```

### Adding an API method

1. Put the request in the relevant service under `lib/src/services/`. Extend
   `BaseService` and use `executeApiCall` so transport, JSON and API errors are mapped.
2. Reuse `createMessageBody` for `/messages` payloads.
3. Add a typed response under `lib/src/utils/response/` if the shape is new, and export
   it from `responses.dart`.
4. Expose the method on `WhatsApp` if it belongs to the high-level client.
5. Add focused unit tests under `test/unit/` using `ApiHarness`/`FakeTransport`.
6. Add live coverage under `test/integration/` only when it is meaningful and safe.
7. Update `README.md`, `CHANGELOG.md` and the documentation site
   (`../whatsapp-flutter.github.io`).

## API Notes

- `Request` uses `WhatsAppHttpResponse` (not `package:http`). All 2xx responses are
  accepted.
- Media uploads are multipart; resumable uploads are raw bytes with a `file_offset`
  header.
- Media downloads return bytes and the response `content-type`.
- Webhook payloads are under the top-level `entry` key, and `X-Hub-Signature-256` is
  HMAC-SHA256 over the **raw** body with the Meta app secret.
- Never log or expose access tokens or app secrets.

## Testing

```bash
dart pub get
dart format lib test tool
dart analyze --fatal-warnings
dart test
```

Live tests:

```bash
RUN_INTEGRATION=true dart test test/integration
```

Integration tests read `.env` (ignored by git and `.pubignore`). Keep them skipped by
default; CI must never require real credentials.

## Releases

1. Update `version` in `pubspec.yaml`.
2. Update `CHANGELOG.md` and the docs site.
3. Run format, analyze, unit tests and the web compile check.
4. Tag with `vX.Y.Z`; `.github/workflows/publish.yml` validates the tag and publishes.

## Documentation

The Docusaurus site lives in `../whatsapp-flutter.github.io`. Use **bun** for all
commands (`bun install`, `bun run build`). When publishing a new package version, add a
matching docs version with `bun run docusaurus docs:version <version>`.
