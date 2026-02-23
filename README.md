# MovieApp

A native iOS app for browsing popular movies and TV shows, built entirely in SwiftUI. Data comes from the [TMDB API](https://developer.themoviedb.org/docs) (The Movie Database).

---

## Features

**Home**
- Popular movies and TV shows in horizontal carousels
- Infinite scroll pagination — new pages load automatically as you reach the end
- Pull to refresh
- Sections fail independently — if one carousel errors, the other still loads

**Search**
- Searches movies and TV shows simultaneously using TMDB's multi-search endpoint
- Results appear as you type, with a 500ms debounce to avoid spamming the API
- Paginated results with infinite scroll
- Tap a result to dismiss the search sheet and go straight to the detail page

**Detail page**
- Full-bleed backdrop image with title, tagline, and key stats overlaid
- Genres, runtime/seasons, vote count, release year, original language
- Share button generates a formatted text summary with the TMDB link
- Favorite button saves or removes the title — state is reflected immediately and persists between launches
- If a trailer is available, a Play Trailer button opens it directly in the YouTube app (falls back to Safari if the app isn't installed)
- Custom back button with a frosted glass background so it's readable over any backdrop colour

**Favorites**
- Grid of all saved titles
- Tap any card to go to its detail page
- Long press a card for a context menu with a "Remove from Favorites" option
- Favorites are stored locally in Core Data and survive app restarts

---

## Architecture

The app follows **Clean Architecture** with three layers — Domain, Data, and Presentation.

**Domain** has no external dependencies. It defines the models, repository protocols, and use cases. Each use case does exactly one thing (`GetPopularMoviesUseCase`, `AddFavoriteUseCase`, etc.).

**Data** implements the Domain protocols — a generic `NetworkClient`, DTOs decoded from the API, mappers that convert DTOs into Domain models, and a Core Data stack for favorites.

**Presentation** is the SwiftUI layer. It reads Domain models and knows nothing about the network or database.

### Navigation — Coordinator pattern

Navigation uses a generic `Coordinator<CoordinatorPage>` class (marked `@Observable`) that owns the `NavigationPath` and the active sheet. Views read the coordinator from the SwiftUI environment and call `coordinator.push(...)` or `coordinator.pop(...)` — they never navigate themselves.

`MainCoordinatorPages` is a Swift enum where each case is a route. The enum conforms to `Coordinatable` (`View & Identifiable & Hashable`), and its `body` delegates to a private `CoordinatorPageView` struct that reads `AppFactory` from the environment as a proper stored property — this is important because SwiftUI can only correctly resolve `@Environment` values on stored properties of a `View`, not as local variables inside `body`.

`CoordinatorStack` wraps a `NavigationStack`, wires `navigationDestination` and `sheet` to the coordinator's state, and injects the coordinator into the environment for everything below it.

### Dependency Injection

`DIContainer` is a singleton that assembles all dependencies — network client, repositories, and use cases — using `lazy var` so they're only created on first access.

`AppFactory` sits on top of it and builds complete View + ViewModel pairs. It's injected into the SwiftUI environment via a custom `EnvironmentValues` entry so `CoordinatorPageView` can access it without needing it passed through every layer.

---

## Folder Structure

```
├── App/                    Entry point
├── Core/                   Networking, DI, extensions
├── Data/                   DTOs, mappers, repositories, Core Data
├── Domain/                 Models, protocols, use cases
└── Presentation/
    ├── Components/         Reusable UI (cards, skeletons, error views)
    ├── Features/           Main, Details, Search, Favorites
    └── Navigation/         Coordinator, CoordinatorStack, CoordinatorPages
```

---

## API & Setup

Uses [TMDB API v3](https://developer.themoviedb.org/docs). Add your Bearer token in `Core/Utilities/APIConstants.swift`:

```swift
static let bearerToken = "Bearer YOUR_TOKEN_HERE"
```

**Dependencies:** [Kingfisher](https://github.com/onevcat/Kingfisher) for image loading and caching.
