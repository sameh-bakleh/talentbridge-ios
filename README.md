# TalentBridge iOS

A Swift 6 iOS client for TalentBridge, built around clean consumption of the GraphQL backend API: https://github.com/sameh-bakleh/talentbridge-api

> Portfolio project — no real users or production traffic.

[![CI](https://github.com/sameh-bakleh/talentbridge-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/sameh-bakleh/talentbridge-ios/actions/workflows/ci.yml)

![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-native-0d1117?logo=swift&logoColor=F05138)
![TCA](https://img.shields.io/badge/TCA-Composable_Architecture-a78bfa)
![GraphQL](https://img.shields.io/badge/GraphQL-client-E10098?logo=graphql&logoColor=white)

## Architecture

```
TalentBridge/
├── App/              # Root AppFeature, session shell
├── Core/
│   ├── Networking/   # GraphQLClient (URLSession, async/await)
│   ├── Storage/      # Keychain token store
│   ├── Dependencies/ # TCA dependency injection
│   └── DesignSystem/
└── Features/
    ├── Auth/         # Login
    ├── Jobs/         # List + filters
    ├── JobDetails/   # Save / apply
    ├── SavedJobs/
    ├── Applications/
    └── Profile/
```

Each feature uses **State / Action / Reducer** (The Composable Architecture). Views are thin SwiftUI bindings; async GraphQL calls run in reducer effects. Dependencies are injected for testability.

## How it consumes the GraphQL API

The app talks to **[talentbridge-api](https://github.com/sameh-bakleh/talentbridge-api)** over `POST /graphql` with Sanctum bearer tokens.

| Concern | Implementation |
|---------|----------------|
| **Auth** | `login` mutation → token stored in Keychain |
| **Jobs** | `jobs` query with keyword/city filters + pagination |
| **Saved** | `saveJob` / `unsaveJob` mutations |
| **Apply** | `applyToJob` mutation |
| **Profile** | `me` query, `logout` mutation |

Schema contract: [`graphql/schema.graphql`](graphql/schema.graphql) (mirrors the API repo). Operations are implemented in `GraphQLClient` — Apollo codegen config included for optional migration.

Default base URL (Xcode scheme): `http://127.0.0.1:8000/graphql`

## Build & run

**Requirements:** Xcode 16+, iOS 17+, [XcodeGen](https://github.com/yonaskolb/XcodeGen)

```bash
brew install xcodegen   # once
xcodegen generate
open TalentBridge.xcodeproj
```

1. Start [talentbridge-api](https://github.com/sameh-bakleh/talentbridge-api) locally
2. Run **TalentBridge** on a simulator
3. Sign in: `candidate@talentbridge.demo` / `password`

### CLI build & test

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

## License

MIT — see [LICENSE](LICENSE).

## Author

**Sameh Bakleh** — [GitHub](https://github.com/sameh-bakleh)
