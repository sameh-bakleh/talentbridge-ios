# TalentBridge iOS

Native **Swift 6** recruitment marketplace client — SwiftUI, The Composable Architecture (TCA), and a typed GraphQL client for the paired [TalentBridge API](https://github.com/sameh-bakleh/talentbridge-api).

[![CI](https://github.com/sameh-bakleh/talentbridge-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/sameh-bakleh/talentbridge-ios/actions/workflows/ci.yml)

![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-native-0d1117?logo=swift&logoColor=F05138)
![TCA](https://img.shields.io/badge/TCA-Composable_Architecture-a78bfa)
![GraphQL](https://img.shields.io/badge/GraphQL-client-E10098?logo=graphql&logoColor=white)
![Sentry](https://img.shields.io/badge/Sentry-observability-362D59?logo=sentry&logoColor=white)

## Paired backend

This app is the mobile half of a deliberate **API contract showcase**:

| Repo | Role |
|------|------|
| **[talentbridge-api](https://github.com/sameh-bakleh/talentbridge-api)** | Laravel GraphQL API — auth, jobs, applications, admin |
| **talentbridge-ios** (this repo) | Swift 6 TCA client consuming the same schema |

Run the API locally, then point the app at `http://127.0.0.1:8000/graphql`.

## Architecture

```
TalentBridge/
├── App/              # Root AppFeature, session shell
├── Core/
│   ├── Networking/   # GraphQLClient (URLSession)
│   ├── Storage/      # Keychain token store
│   ├── Dependencies/ # TCA dependency injection
│   ├── DesignSystem/
│   └── Observability/# Sentry hooks
└── Features/
    ├── Auth/         # Login
    ├── Jobs/         # List + filters
    ├── JobDetails/   # Save / apply
    ├── SavedJobs/
    ├── Applications/
    └── Profile/
```

Each feature uses **State / Action / Reducer** with async `.run` effects for GraphQL calls. Views are thin SwiftUI bindings — business logic lives in reducers and the GraphQL client.

## Features

- Login with Sanctum bearer token stored in **Keychain**
- Jobs list with keyword/city filters, pull-to-refresh
- Job detail — save/unsave, apply
- Saved jobs and application status tabs
- Profile + logout
- Loading, empty, and error states

## Requirements

- Xcode 16+
- iOS 17+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Setup

```bash
brew install xcodegen   # once
xcodegen generate
open TalentBridge.xcodeproj
```

1. Start [talentbridge-api](https://github.com/sameh-bakleh/talentbridge-api) locally (`php artisan serve`)
2. Run the **TalentBridge** scheme on a simulator
3. Scheme env var `GRAPHQL_BASE_URL` = `http://127.0.0.1:8000/graphql` (default)
4. Sign in: `candidate@talentbridge.demo` / `password`

## Build & test (CLI)

```bash
xcodegen generate
xcodebuild build \
  -project TalentBridge.xcodeproj \
  -scheme TalentBridge \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.4' \
  CODE_SIGNING_ALLOWED=NO \
  -skipMacroValidation

xcodebuild test \
  -project TalentBridge.xcodeproj \
  -scheme TalentBridge \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.4' \
  CODE_SIGNING_ALLOWED=NO \
  -skipMacroValidation
```

## GraphQL / codegen

Operations match [`talentbridge-api/graphql/schema.graphql`](https://github.com/sameh-bakleh/talentbridge-api/blob/main/graphql/schema.graphql).

The app ships a hand-written `GraphQLClient`. For Apollo iOS codegen, copy the schema from the API repo and run:

```bash
# after installing Apollo CLI
./apollo-ios-cli generate --path apollo-codegen-config.json
```

Update `apollo-codegen-config.json` `schemaSearchPaths` to point at your local clone of `talentbridge-api`.

## Sentry

Set `SENTRY_DSN` in the Xcode scheme environment. Leave empty for local development (SDK stays disabled).

## License

MIT — see [LICENSE](LICENSE).

## Author

**Sameh Bakleh** — [GitHub](https://github.com/sameh-bakleh)
