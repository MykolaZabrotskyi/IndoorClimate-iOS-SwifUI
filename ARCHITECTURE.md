# iOS App Architecture — MVVM-C

## 1. Overview

This document describes the architecture used in this project: **MVVM-C**
(Model–View–ViewModel–Coordinator) with a strict layered dependency direction,
plus a small set of supporting patterns (Assembly, UseCase, StateFactory) that
are added to a feature only when its complexity actually justifies them.

The project currently uses a **folder-based** layering — `App` / `Features` /
`Core` exist as Xcode groups inside a single target, not as separate Swift
packages yet. The boundaries below are drawn so they can become SPM modules
later without moving files around — see
[§12 Future: splitting into SPM packages](#12-future-splitting-into-spm-packages).

### Layering rule

```
App        → knows about every Feature and about Core
Features   → know only about Core (never about each other)
Core       → knows about nobody
```

Today this is enforced by convention (folders + code review). Once split into
packages, the compiler enforces it.

---

## 2. Component responsibilities

### Model
Two kinds of data type:
- **DTO** (`Data/DTOs`) — mirrors the network response shape exactly (`Codable`).
- **Domain Model** (`Domain/Models`) — clean, UI- and network-agnostic type
  used by everything downstream of the mapper.

### View
A SwiftUI view. Renders a `ViewState`, forwards user actions to the
ViewModel. No formatting logic, no business logic, no navigation calls.

### ViewModel
Presentation logic only. Three hard rules:
1. No `import UIKit` / concrete SwiftUI view types — Foundation and
   Observation only.
2. No direct reference to its View.
3. No navigation — it only signals intent (a closure or delegate call); the
   Coordinator decides where to go.

Implemented with `@Observable` + main-actor isolation (Swift 6.2 default),
**not** `ObservableObject` / `@Published`.

### Coordinator
Owns navigation for one feature (or for the whole app, for the root
coordinator). Creates the feature's `Assembly`, owns the `NavigationPath`,
listens to intent closures from the ViewModel, and decides push / present /
dismiss.

### Assembly (a.k.a. Factory / Builder)
Constructs a screen: creates the ViewModel with its dependencies and returns
the View. Keeps the Coordinator from having to know how many services a
ViewModel needs.

### StateFactory
A pure function: `(raw data) -> ViewState`. All display formatting (dates,
currency, localized strings) lives here, not in the ViewModel. Fully
unit-testable without mocking any service.

### UseCase — *optional layer*
One business rule / one business operation, independent of UI. Add it when a
rule is reused across screens, or when it combines several data sources or
validation steps. Skip it when a ViewModel only needs a single, unconditional
service call — a UseCase that just forwards to one service call is
boilerplate, not architecture.

---

## 3. Data flow

```
Service (Data/)
   ↓ DTO
Mapper (Data/Mappers/)
   ↓ Domain Model
UseCase (Domain/UseCases/)            [optional]
   ↓ Domain Model / Error
ViewModel (@Observable, main-actor)
   ↓ delegates formatting
StateFactory (Presentation/StateFactory/)
   ↓ ViewState
View (SwiftUI)
```

Every arrow is an independent test seam — see §8.

---

## 4. Project structure

```
App/
├── Lifecycle/
│   ├── <AppName>App.swift          // @main, ~10 lines, no logic
│   └── AppDelegate.swift            // push notifications, 3rd-party SDK bootstrap
├── Navigation/
│   └── AppCoordinator.swift         // root flow: onboarding vs main, deep links
├── DI/
│   └── AppContainer.swift           // composition root, conforms to every
│                                     // Feature's Dependencies protocol
├── Configurations/
│   ├── Config.swift
│   └── Debug.xcconfig / Release.xcconfig
└── Resources/
    ├── Assets.xcassets              // app icon, launch screen only
    └── LaunchScreen.storyboard

Core/
├── Architecture/
│   ├── Coordinator.swift            // base protocol
│   └── Assembly.swift               // base protocol
├── Network/
│   ├── APIClient.swift
│   ├── Endpoint.swift
│   ├── NetworkError.swift
│   └── TokenManager.swift
├── Storage/
│   ├── Keychain/
│   └── Preferences/
├── DesignSystem/
│   ├── Theme/
│   ├── Components/
│   └── Modifiers/
├── Services/
│   ├── Analytics/
│   ├── Permissions/
│   └── Logger/
├── Models/                          // ONLY truly cross-feature domain models
└── Extensions/                      // generic, feature-agnostic only

Features/
└── <FeatureName>/
    ├── Presentation/
    │   ├── Views/
    │   │   ├── <FeatureName>View.swift
    │   │   └── Components/          // feature-specific UI only
    │   ├── ViewModels/
    │   │   └── <FeatureName>ViewModel.swift
    │   └── StateFactory/
    │       ├── <FeatureName>ViewState.swift
    │       └── <FeatureName>ViewStateFactory.swift
    ├── Domain/
    │   ├── Models/
    │   ├── Protocols/                // dependency inversion boundary
    │   └── UseCases/                 // optional, see §9
    ├── Data/
    │   ├── <FeatureName>Service.swift
    │   ├── DTOs/
    │   └── Mappers/
    └── Navigation/
        ├── <FeatureName>Route.swift
        ├── <FeatureName>Coordinator.swift
        └── <FeatureName>Assembly.swift
```

**Placement test for `Core`:** if deleting a file from `Core` breaks only one
feature, it does not belong in `Core`.

---

## 5. Navigation

- Each feature owns a `Route: Hashable` enum and a `Coordinator` holding a
  `NavigationPath`.
- Screens are built via the feature's `Assembly`, which returns `some View`
  and wires the ViewModel's intent closures to the Coordinator.
- **Cross-feature navigation:** a feature never imports another feature. It
  exposes a generic closure (e.g. `onOpenSettings: (() -> Void)?`); only a
  shared parent that already knows about both features (typically the
  app-level tab/root coordinator) wires the closure to an actual transition.

```swift
// inside FeatureA — no import of FeatureB
coordinator.onOpenSettings = { /* set by the parent, not by FeatureA itself */ }

// at the composition root (App) — allowed to know about every feature
featureACoordinator.onOpenSettings = { [weak self] in
    self?.selectedTab = .settings
}
```

---

## 6. Dependency Injection

- `AppContainer` (in `App/DI`) is the single composition root: it
  instantiates every concrete service (`NetworkService`, `BluetoothManager`,
  …) defined in `Core`.
- Each feature declares a **narrow** `Dependencies` protocol listing only
  what it needs; `AppContainer` conforms to it via an extension.

```swift
protocol <FeatureName>Dependencies {
    var someService: SomeServiceProtocol { get }
}
extension AppContainer: <FeatureName>Dependencies {}
```

This makes a feature's dependency footprint self-documenting from its
protocol alone, and lets tests / `#Preview` supply a lightweight mock
container instead of the full `AppContainer`.

---

## 7. Concurrency (Swift 6.2)

- Strict concurrency is on (`swiftLanguageModes: [.v6]`).
- Default actor isolation is `MainActor`: Views, `@Observable` classes and
  ViewModels are main-actor-isolated without manual `@MainActor`
  annotations.
- `@concurrent` marks code that should intentionally run off the main actor
  (heavy parsing, CPU-bound mapping).
- ViewModels use `@Observable`, not `ObservableObject` / `@Published`.

---

## 8. Testing strategy

| Layer        | Tested in isolation from        | What it verifies                                |
|--------------|----------------------------------|--------------------------------------------------|
| UseCase      | Service (mocked)                 | business rules, error cases                       |
| StateFactory | everything — pure function       | formatting, localization, edge-case input          |
| ViewModel    | UseCase / Service (mocked)       | orchestration, loading/error state transitions      |

No test in any of these layers touches UIKit, runs a simulator, or opens a
live network connection.

---

## 9. When to add the optional layers

| Layer        | Add it when…                                                          | Skip it when…                                       |
|--------------|--------------------------------------------------------------------------|--------------------------------------------------------|
| UseCase      | a rule is reused in 2+ places, or combines multiple sources/steps         | it would just wrap one unconditional service call        |
| Assembly     | the ViewModel takes 4+ dependencies, or the screen has multiple entry points | the feature has one simple screen                      |
| StateFactory | formatting logic is non-trivial or reused across states                    | the ViewState would be a near 1:1 copy of the domain model |

Complexity should grow with a feature's real needs, not be applied uniformly
to every folder under `Features/`.

---

## 10. Naming conventions

- UseCase: `Verb + Noun + UseCase` (`FetchDevicesUseCase`, not
  `DeviceUseCase`).
- Route enum: `<FeatureName>Route`.
- Service protocols: pick one suffix convention and use it everywhere — this
  project uses `-ing` (`BluetoothServicing`, `NetworkServicing`).

---

## 11. Example: minimal feature skeleton

A compact, copy-pasteable skeleton for a new feature (`DeviceList` used as
the example):

```swift
// Domain/Models/Device.swift
struct Device: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let batteryLevel: Int
}

// Domain/Protocols/DeviceServicing.swift
protocol DeviceServicing {
    func fetchDevices() async throws -> [Device]
}

// Presentation/StateFactory/DeviceListViewStateFactory.swift
struct DeviceListViewStateFactory {
    func make(from input: DeviceListViewStateFactoryInput) -> DeviceListViewState {
        switch input {
        case .loading: return DeviceListViewState(kind: .loading)
        case .loaded(let devices): return DeviceListViewState(kind: .loaded(devices))
        case .error(let error): return DeviceListViewState(kind: .error(error.localizedDescription))
        }
    }
}

// Presentation/ViewModels/DeviceListViewModel.swift
@Observable
final class DeviceListViewModel {
    private(set) var state: DeviceListViewState
    var onDeviceSelected: ((Device) -> Void)?

    private let service: DeviceServicing
    private let stateFactory: DeviceListViewStateFactory

    init(service: DeviceServicing, stateFactory: DeviceListViewStateFactory) {
        self.service = service
        self.stateFactory = stateFactory
        self.state = stateFactory.make(from: .loading)
    }

    func loadDevices() async {
        state = stateFactory.make(from: .loading)
        do {
            let devices = try await service.fetchDevices()
            state = stateFactory.make(from: .loaded(devices))
        } catch {
            state = stateFactory.make(from: .error(error))
        }
    }
}

// Navigation/DeviceListRoute.swift
enum DeviceListRoute: Hashable {
    case detail(Device)
}

// Navigation/DeviceListAssembly.swift
struct DeviceListAssembly {
    let dependencies: DeviceListDependencies

    func makeRoot(onDeviceSelected: @escaping (Device) -> Void) -> some View {
        let viewModel = DeviceListViewModel(
            service: dependencies.deviceService,
            stateFactory: DeviceListViewStateFactory()
        )
        viewModel.onDeviceSelected = onDeviceSelected
        return DeviceListView(viewModel: viewModel)
    }
}

// Navigation/DeviceListCoordinator.swift
@Observable
final class DeviceListCoordinator {
    var path = NavigationPath()
    private let assembly: DeviceListAssembly

    init(assembly: DeviceListAssembly) { self.assembly = assembly }

    func makeRoot() -> some View {
        assembly.makeRoot { [weak self] device in
            self?.path.append(DeviceListRoute.detail(device))
        }
    }
}
```

---

## 12. Future: splitting into SPM packages

`App` / `Features` / `Core` are deliberately drawn so each can become a
Swift Package later without moving files between folders — only
`Package.swift` manifests get added. When that migration happens:

- Cross-feature navigation keeps working via closures (§5); if a shared
  `NavigationPath` across features is ever needed, a `Route` protocol
  declared in `Core/Architecture` lets a parent package combine feature
  routes without features depending on each other.
- Public API surface must be marked explicitly (`public`) — everything else
  stays `internal` by default, which is exactly the encapsulation already
  assumed in this document.
- Migrate one feature at a time, starting with the one that has the fewest
  dependencies.
