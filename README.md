# Syver
> Syver is a production-quality iOS application with a Safari Web Extension designed to enhance everyday browsing through automation, privacy features, and AI-powered summaries.

The project was built with a strong focus on architecture, correctness, performance, and long-term maintainability, and is publicly available on the App Store.

## App Store & Demo

- 📱 **App Store:** https://apps.apple.com/app/syver/id6744258944
- 🎬 **Demo video:**  https://dai.ly/k60W78DyNAsGzxEC4wK

---

Syver consists of three tightly integrated components:

### iOS Host App
SwiftUI app for configuration, OpenRouter integration, and managing AI-generated summaries.

### Safari Web Extension
Provides gesture-based auto-scroll, cookie banner automation, and AI summaries directly from webpages.

### Safari Content Blocker
Native Safari content blocker (6k+ ad & tracking domains).

---

## Table of Contents

1. [Key Features](#key-features)
2. [Architecture](#architecture)
   - [Navigation & Coordination (MVVM + C)](#navigation--coordination-mvvm--c)
   - [Dependency Management & ViewModel Factory](#dependency-management--viewmodel-factory)
   - [Theme Management](#theme-management)
3. [Data & Persistence](#data--persistence)
   - [Offline-First Data Strategy](#offline-first-data-strategy)
   - [SwiftData + CloudKit Persistence](#swiftdata--cloudkit-persistence)
4. [Safari Extension Integration](#safari-extension-integration)
   - [Settings Synchronization](#settings-synchronization)
   - [PendingSummary Import Pipeline](#pendingsummary-import-pipeline)
5. [AI & Networking](#ai--networking)
   - [OpenRouter Integration](#openrouter-integration)
   - [Caching, TTL & Retry with Jitter](#caching-ttl--retry-with-jitter)
6. [Pagination & Performance](#pagination--performance)
7. [Backend (Vapor)](#backend-vapor)
8. [On-Device Machine Learning](#on-device-machine-learning)
9. [Testing Strategy](#testing-strategy)
10. [CI / CD](#ci--cd)
11. [Project Structure](#project-structure)
12. [Screenshots](#screenshots)
13. [License](#license)
14. [Contact](#contact)

---

## Key Features

- **Auto Scroll** – gesture‑driven, hands‑free reading
- **Content Blocker** – native Safari content blocking (ads & trackers)
- **Cookie Clicker** – automated cookie banner handling
- **AI Summaries** – generated via OpenRouter using user‑selected models with the user’s own API key
- **Offline‑First Architecture** – app fully usable without network, with graceful degradation and cached data
- **SwiftData + CloudKit Sync** – summaries synced across devices
- **Safari Extension ↔ Host App Sync** – instant bidirectional settings synchronization via App Groups
- **CloudKit-based Event Queue** – durable, idempotent summary import from Safari Extension
- **Custom Vapor Backend** – cached AI model metadata, OpenRouter model fetching, and enforced minimum app version
- **On-Device Machine Learning** – Create ML models trained per language family for summary categorization
- **Deterministic Unit Tests** – business logic–focused ViewModel tests using fakes, stubs, and spies

---

## Architecture

### Navigation & Coordination (MVVM + C)

Syver uses an **MVVM + Coordinator** architecture with a single `AppCoordinator` acting as the navigation authority.

Key characteristics:

- `NavigationStack(path:)` driven by a strongly typed `Route` enum
- Centralized `.sheet` presentation managed via a `Sheet` enum
- ViewModels never own navigation state and instead depend on the `AppCoordinating` protocol

Important design decisions:

- ViewModels are created once and retained by the coordinator  
  This intentionally allows them to preserve in-memory state across navigation.
- **Exception:** `SummaryDetailViewModel` is created per summary instance by design, as each summary represents a distinct context.
- No heavy work is performed in ViewModel initializers — all expensive operations are triggered from `.task` / `.onAppear`, ensuring instant application launch.

---

### Dependency Management & ViewModel Factory

`ViewModelFactory` serves as the **single composition root** for the application and is responsible for creating:

- Services
- `ModelContext`
- API clients

Benefits of this approach:

- Services are instantiated once and shared across the app
- ViewModels have lightweight initializers
- Full testability via protocol-based dependencies
- No over-engineered dependency injection container

This keeps the dependency graph explicit, simple, and easy to reason about.

---

### Theme Management

Global UI theming is handled by `ThemeService`.

Key properties:

- Implemented as a singleton used **only** in the composition layer (`App` / SwiftUI environment)
- Exposed to ViewModels via `ThemeServiceProtocol`
- Backed by `@AppStorage`, providing instant persistence and live UI updates

ViewModels remain fully mockable and deterministic, as the singleton does not leak into business logic.

This approach avoids unnecessary DI complexity for a trivial global state while preserving testability and architectural clarity.

---

## Data & Persistence

### Offline-First Data Strategy

Syver is designed with an **offline-first data strategy**, where local data is always treated as the primary source of truth.

The app follows these principles:

- Local data is loaded first whenever available
- Data freshness is validated using TTL-based cache metadata
- Background refreshes are performed opportunistically when network access is available
- Race conditions are prevented through explicit loading state guards and a single ViewModel instance per flow
- Network failures do not disrupt the user experience

Errors are surfaced **only** when the user explicitly triggers a refresh action.  
Background refresh failures are intentionally silent to avoid unnecessary UX interruptions.

---

### SwiftData + CloudKit Persistence

Syver uses **native SwiftData + CloudKit synchronization**, automatically syncing data across devices via the user’s iCloud account using a private CloudKit database.

The following domain models are persisted and synchronized: `Summary`, `AIModel`, `AIModelCache`.

---

## Safari Extension Integration

### Settings Synchronization

All user preferences are stored in **App Group UserDefaults**, enabling instant, bidirectional synchronization between the Safari popup and the iOS host app.

Both targets refresh their state when becoming active (Safari popup visibility changes and app scene phase transitions), ensuring settings stay in sync without polling, duplication, or race conditions.

---

### PendingSummary Import Pipeline

Safari Extensions cannot write directly to SwiftData.  
Syver uses **CloudKit as a durable event queue** to bridge this gap.

The Safari Extension creates `PendingSummary` records in CloudKit, which the host app opportunistically imports when launched, brought to the foreground, or when summaries are accessed.

The import process is **idempotent**, ensuring summaries are never duplicated, and processed records are removed from CloudKit after successful local persistence.

**Why CloudKit instead of App Groups?**

- Durable, persistent storage
- Native multi-device support
- Data survives app reinstall
- Natural integration with SwiftData

The trade-off — requiring at least one app launch with network access — was accepted deliberately in favor of durability and cross-device consistency.


## AI & Networking

### OpenRouter Integration

Syver integrates with OpenRouter using a **bring-your-own-key** model.

- Users provide their own OpenRouter API key
- Select a preferred AI model from OpenRouter
- Requests are sent directly to OpenRouter
- Usage credits are billed on the user’s account
- Syver never sees or stores AI responses remotely

---

### Caching, TTL & Retry with Jitter

AI model metadata is cached locally using TTL-based freshness validation.

Network retries use **randomized jitter** to prevent synchronized retry spikes (the thundering herd problem), improving stability and resilience under transient failures.

---

## Pagination & Performance

`SummariesView` uses **manual pagination**.

- Fetch descriptors with `fetchLimit` and `fetchOffset`
- Server-side filtering via predicates (category and search text)
- Debounced search input (500 ms) to avoid unnecessary reloads
- Infinite scrolling triggered by a bottom `ProgressView`
- Incremental deletion without full list reloads

This approach provides:

- Faster initial load times
- Lower memory usage
- Smooth scrolling with thousands of records
- Reduced CPU / GPU usage

---

## Backend (Vapor)

> 🔗 **Backend repository:** https://github.com/drab111/Syver-backend

Syver is backed by a lightweight **Vapor-based backend** that serves as a stable integration layer between the iOS app, Safari Extension, and OpenRouter.

The backend is intentionally minimal and focuses on responsibilities that benefit from being centralized server-side.

### Responsibilities

- **AI model discovery**
  - Fetches available models from OpenRouter using a server-side API key
  - Normalizes and deduplicates model metadata
  - Caches responses to reduce upstream requests and improve reliability

- **App version enforcement**
  - Exposes a configuration endpoint used by the iOS app to enforce a minimum supported version
  - Enables remote, server-driven update requirements without client redeploys

The backend does **not** store user data, summaries, or AI responses, and acts purely as an integration and control layer.  
More implementation details are documented in the backend repository.

---

## On-Device Machine Learning

Syver uses **custom on-device text classification models** trained with Create ML.

Separate models are trained per language family (Latin, CJK, Indic, Cyrillic, Arabic) and selected automatically based on detected language.

Classification is performed **only when the user chooses to save a summary to the host app**, ensuring minimal overhead and keeping the browsing experience lightweight.

---

## Testing Strategy

Syver uses **deterministic unit tests** focused on ViewModel business logic.

- Extensive use of test doubles (fakes, stubs, and spies)
- Protocol-based dependencies for full isolation and repeatability
- Coordinator interactions verified via spies only when navigation decisions are driven by business logic

Tests intentionally avoid trivial UI or navigation assertions (e.g. button → view transitions) and instead focus on validating meaningful application behavior, state transitions, and edge cases.

---

## CI / CD

Syver uses **Xcode Cloud** for continuous integration and delivery.

- Triggered automatically on updates to the `main` branch
- Automated build, test, version bumping, and archive
- Upload to App Store Connect
- Distribution to TestFlight (internal and external testers)
- Post-distribution notifications

---

## Project Structure

The repository is organized into clearly separated modules reflecting application boundaries and responsibilities:

```text
Syver
├── App
├── DTOs
├── Models
├── Services
│   └── Network
├── ViewModels
├── Views
│   └── Shared
│
Syver Extension
├── Resources
├── Services
├── TextClassifiers
│
Syver Content Blocker
├── BlockerLists
├── Sources
│
SyverTests
├── TestDoubles
│   ├── Fakes
│   ├── Spies
│   └── Stubs
└── ViewModelTests
```

---

## Screenshots

<p align="center">
  <img src="Screenshots/dashboard.png" width="260" alt="Dashboard">
  <img src="Screenshots/safaripopup.png" width="260" alt="Safari Extension">
  <img src="Screenshots/summaries.png" width="260" alt="Summaries">
</p>

<p align="center">
  <img src="Screenshots/editsummary.png" width="260" alt="Edit Summary">
  <img src="Screenshots/modelselection.png" width="260" alt="AI Model Selection">
  <img src="Screenshots/aimodel.png" width="260" alt="AI Model Details">
</p>

---

## License

This project is licensed under:

**Creative Commons Attribution‑NonCommercial‑NoDerivatives 4.0 International**

See `LICENSE` for details.

---

## Contact

If you have any questions about the project, feel free to reach out at:
**wiktor.drab@icloud.com**

---
