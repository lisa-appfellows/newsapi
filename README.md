# NewsAPI

iOS SwiftUI client for [NewsAPI.org](https://newsapi.org) `/v2/everything`.

**v1 focus:** a trustworthy live feed path — composition root, transport/retry seams, generation-guarded loads, fixture vs live, and unit tests around networking and the loader. Caching and top-headlines are intentionally out of scope.

## Requirements

- Xcode 16+ (recommended; CI uses latest stable on macOS 15)
- iOS 17.2+
- Optional: a [NewsAPI](https://newsapi.org) developer key for Live mode

## Setup

1. Clone the repo.
2. Copy the secrets example and add your key:

   ```bash
   cp NewsAPI/Environment/Secrets.xcconfig.example NewsAPI/Environment/Secrets.xcconfig
   ```

3. Set `NEWS_API_KEY` in `Secrets.xcconfig` (this file is gitignored — do not commit it).
4. Open `NewsAPI.xcodeproj` and run the **NewsAPI** scheme.

Without a valid key, the app runs in **Fixture** mode. Live stays disabled until a real key is present (`replace_me` and empty values do not count).

## Fixture vs Live

| Mode | When | Behavior |
|------|------|----------|
| Fixture (default) | Launch, or no valid API key | In-memory paginated feed + bundled images |
| Live | Valid key + toggle to Live | `GET /v2/everything` with `sources`, `language`, `pageSize`, `page`; key sent via `X-Api-Key` |

Use the toolbar **FIXTURE / LIVE** chip to switch. The toggle is disabled when no valid key is configured.

## What’s in v1

- Paginated news feed with pull-to-refresh and load-more
- Retry on timeouts / lost network / 500–504 (jittered backoff)
- Offline and failure empty states + in-feed banners
- Article detail via `SFSafariViewController`
- Downsampled network images
- Unit tests for network, retry, loader, models, and fixtures
- CI running `NewsAPITests` on push/PR to `main`

## Out of scope (later)

- **v2:** SWR-style memory + disk caching (day roll)
- **v3:** SwiftData offline store
- **v4:** `/top-headlines` (second endpoint / architecture flex)

## Developer plan note

NewsAPI’s developer plan caps results at **100**. The feed caps `totalResults` accordingly so load-more stops cleanly instead of retrying a permanent failure.

## Architecture (short)

```
NewsAPIApp (composition root)
  └─ AppEnvironment (fixture/live wiring, API key)
       ├─ FeedLoader + FeedTaskHandler (generation-guarded loads)
       ├─ NetworkClient / FixtureClient (APIClient)
       └─ FeedImageLoader → NetworkImageClient / FixtureImageClient
```

Seams exist where behavior is swapped or tested: `APIClient`, `DataTransporting`, `RetryService`, `APIImageClient`.

## Tests

From Xcode: run the **NewsAPITests** target.

Or from the command line (pick any available iPhone simulator):

```bash
xcodebuild test \
  -project NewsAPI.xcodeproj \
  -scheme NewsAPI \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:NewsAPITests
```

## Case study angle

This is a simple surface on purpose. The v1 work is making that path reliable and testable: retries, cancellation/generation guards, fixture without a key, and loader/network coverage — not feature breadth.
