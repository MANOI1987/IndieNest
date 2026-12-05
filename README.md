# IndieNest — iOS Indie Game Discovery & Community App

**IndieNest** is a native iOS community application built with **SwiftUI** and **SQLite (GRDB)** for discovering, reviewing, and sharing indie games from **itch.io**. It bridges indie game developers and players with curated discovery feeds, real-time ratings, automatic Open Graph cover fetching, and an in-app YouTube trailer player.

---

## Key Highlights

- **Native iOS Experience (SwiftUI):** Built with modern `@Observable` state management, adaptive Light/Dark Mode theming (`AppTheme`), and VoiceOver accessibility support.
- **Relational SQLite & Safe Migrations (`GRDB`):** 4 normalized tables (`users`, `games`, `reviews`, `bookmarks`) with foreign key constraints (`ON DELETE CASCADE`) and automated schema migrations (`DatabaseMigrator`).
- **2-Layer Role-Based Access Control (RBAC) & Security:** Supports **Player** and **Developer** roles enforced at both the UI and database transaction layers, paired with `CryptoKit` SHA-256 password hashing and parameterized SQL queries.
- **Automatic Open Graph Cover Scraping:** Developers only need to paste an itch.io game URL—`ItchCoverFetcher` asynchronously fetches and parses `<meta property="og:image">` to populate game cover art.
- **Hybrid In-App YouTube Trailer Player:** Parses standard, short, embed, and `youtu.be` links (`YouTubeLink`) to play trailers inline via `WKWebView` with a `SFSafariViewController` fallback.
- **Real-Time Hidden Gems Discovery:** Uses SQL aggregation (`GROUP BY` + `HAVING`) to surface high-rated indie titles (average rating `>= 4.0` with `1–5` reviews) that deserve more visibility.
- **Automated Test Suite:** **35 unit tests** across 8 test files using Apple's **Swift Testing** framework (`@Test` / `#expect`) with isolated temporary SQLite databases via dependency injection.

---

## Architecture & Tech Stack

| Layer | Technology / Pattern |
|---|---|
| **UI Framework** | SwiftUI, `NavigationStack`, `TabView` (5-tab layout), `ContentUnavailableView` |
| **State Management** | Swift Observation (`@Observable`, `@Environment`) |
| **Persistence** | SQLite via [GRDB.swift](https://github.com/groue/GRDB.swift) (`DatabaseQueue`, `DatabaseMigrator`) |
| **Security & Auth** | `CryptoKit` (SHA-256), `UserDefaults` session persistence, 2-layer RBAC |
| **Networking & Media** | `URLSession` (`async/await`), `WKWebView`, `SFSafariViewController` |
| **Testing** | Swift Testing (`@Test`, `#expect`) with isolated temporary DB copies |

### Project Structure

```text
IndieNest/
├── AppTheme.swift              # Adaptive Light/Dark colors, 18 genre tag palettes, card styles
├── IndieNestApp.swift          # App entry point & environment injection
├── ContentView.swift           # Auth/MainTabView router
├── Auth/                       # AuthManager, LoginView, RegisterView
├── Models/                     # User, Game (+ GameSummary), Review (+ ReviewWithAuthor), Bookmark
├── Database/                   # DatabaseManager, ItchCoverFetcher, YouTubeLink, SQLite bundles
├── Bookmarks/                  # BookmarksView (saved games + swipe-to-remove)
├── Profile/                    # ProfileView, MyGamesView, CreateGameView, EditGameView
└── Views/
    ├── Navigation/             # MainTabView (5 tabs)
    ├── Feed/                   # HomeFeedView
    ├── Explore/                # ExploreView (search, 18 itch.io genres, sort), DeveloperDetailView
    ├── HiddenGems/             # HiddenGemsView
    ├── GameDetail/             # GameDetailView, ReviewSection, StarRatingView, TrailerPlayerView
    └── Components/             # GameCardView, DeveloperCardView
```

---

## Core Features by Role

| Feature | Player | Developer |
|---|:---:|:---:|
| Sign Up / Sign In / Persistent Session | ✅ | ✅ |
| Home Feed (Latest releases, pull-to-refresh) | ✅ | ✅ |
| Explore (Real-time search, 18 itch.io genres, sort by Latest / Highest Rated) | ✅ | ✅ |
| Hidden Gems (Auto-curated underrated games) | ✅ | ✅ |
| Game Details (itch.io link, inline YouTube trailer, bookmark, 1–5★ review & edit) | ✅ | ✅ |
| Saved Games (Bookmarks list with swipe/button removal) | ✅ | ✅ |
| My Games Management (Create with auto-cover, Edit, Swipe-to-delete) | — | ✅ |

---

## Database Schema

The local SQLite database consists of 4 relational tables with `PRAGMA foreign_keys = ON`:

- **`users`**: `user_id` (PK), `username` (UNIQUE), `email` (UNIQUE), `password` (SHA-256), `role` (`player` / `developer`), `created_at`
- **`games`**: `game_id` (PK), `user_id` (FK → `users`), `title`, `genre`, `cover_url`, `itch_url`, `trailer_url`, `created_at`
- **`reviews`**: `review_id` (PK), `game_id` (FK → `games`), `user_id` (FK → `users`), `rating` (`1–5`), `comment`, `created_at`, `UNIQUE(game_id, user_id)`
- **`bookmarks`**: `bookmark_id` (PK), `user_id` (FK → `users`), `game_id` (FK → `games`), `created_at`, `UNIQUE(user_id, game_id)`

For schema definitions and ER diagrams, see [database/ER_Diagram.md](database/ER_Diagram.md) and [database/sqlite/schema.sql](database/sqlite/schema.sql).

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/MANOI1987/IndieNest.git
   cd IndieNest
   ```
2. **Open in Xcode**
   - Open `IndieNest.xcodeproj` in Xcode (Swift Package Manager will resolve `GRDB` automatically).
3. **Run the App or Tests**
   - Press `⌘R` to run on an iOS Simulator or physical device.
   - Press `⌘U` to run all **35 unit tests** in `IndieNestTests/`.

### Demo Accounts (`test.db`)

All seeded demo accounts use the password **`test1234`**:

| Role | Username | Email |
|---|---|---|
| **Player** | `player1` – `player6` | `player1@test.com` – `player6@test.com` |
| **Developer** | `dev1`, `dev2` | `dev1@test.com`, `dev2@test.com` |

---

## Contributors

- **Chakawee (`@MANOI1987`)** — Database Architecture & Migrations (`GRDB` / SQLite), Authentication & RBAC, Profile & Developer Game Management (`MyGames`, `CreateGame`, `EditGame`, `ItchCoverFetcher`), Bookmarks, and Unit Testing.
- **Doji (`@dojizaza`)** — Core UI/UX, Navigation, Home Feed, Explore & Filtering, Hidden Gems, Game Detail, Reviews, and In-App Trailer Player.
