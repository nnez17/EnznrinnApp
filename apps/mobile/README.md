# Enznrinn — Flutter

Flutter client for the Go API (`apps/api`). Business logic (cycle math, phase
copy, target progress, history filtering/totals) lives in the backend, so this
app only renders what the API returns.

This is the `@enznrinn/mobile` workspace of the Turborepo monorepo; run tasks
from the repo root (`bun run check --filter=@enznrinn/mobile`).

## Requirements

- Flutter 3.50+ / Dart 3.14+
- Android SDK 36 + NDK 28.2 (Android build)
- Xcode 16+ (iOS build)

## Run

```sh
bun install                      # from the repo root, once
bun scripts/flutter.ts pub get
bun scripts/flutter.ts run --dart-define=API_URL=http://<host>:8080
```

`scripts/flutter.ts` resolves the SDK from `FLUTTER_ROOT` or PATH.

`API_URL` defaults to `http://10.0.2.2:8080` on Android (emulator → host) and
`http://localhost:8080` elsewhere. The Go API is served unchanged under
`/api/v1`.

## Checks

```sh
bun scripts/flutter.ts analyze
bun scripts/flutter.ts test        # unit + widget tests
bun scripts/flutter.ts test --tags integration \
  --dart-define=API_URL=http://127.0.0.1:18080 test/api_integration_test.dart
bun scripts/flutter.ts build apk --debug
```

The integration suite needs a running backend with a migrated database (Neon
by default — put the pooled connection string in the repo-root `.env`):

```sh
bun run db:migrate                 # from the repo root; Drizzle owns the schema
bun run --filter=@enznrinn/api dev
```

## Architecture

Feature-first with a shared design system (PRD §7):

```
lib/
├── app/            # router, providers, app state
├── core/
│   ├── config/     # env (API base URL)
│   ├── data/       # API repositories (Dio)
│   ├── design/     # tokens, styles, effects, widgets
│   ├── errors/     # ApiException
│   ├── models/     # domain models
│   ├── network/    # Dio client
│   ├── services/   # APK update channel
│   ├── storage/    # shared_preferences
│   └── utils/      # formatters
└── features/
    ├── savings/        # dashboard, history, targets
    ├── wishlist/
    ├── diary/
    ├── period_tracker/ # server-derived cycle view + UI
    └── settings/       # appearance + theme
```

## Appearance and theme

Two independent axes, both persisted in `shared_preferences` and applied live:

| Axis | Values |
| --- | --- |
| Appearance | `modernIOS`, `liquidGlass`, `regularGlass` |
| Theme | `light`, `dark`, `kharin` |

`LiquidGlassSurface` and `RegularGlassSurface` are separate widgets; neither
falls back to the other. Blur is opt-in per surface and disabled entirely by the
"Efek blur" switch or when the platform reports reduced transparency.
