# 📱 Instagram Feed — Flutter UI/UX Challenge

A pixel-perfect replication of the Instagram Home Feed, built with Flutter.

---

## 🎥 Features

| Feature | Status |
|---|---|
| Stories Tray (gradient ring, "Your Story", viewed state) | ✅ |
| Post Feed (image, carousel, captions, likes, timestamp) | ✅ |
| **Shimmer loading state** (1.5s simulated latency) | ✅ |
| **Pinch-to-Zoom** overlay with spring-back animation | ✅ |
| **Infinite scroll** pagination (lazy-loads 10 posts at a time) | ✅ |
| Like ❤️ toggle (local state + count update) | ✅ |
| Save 🔖 toggle (local state) | ✅ |
| Double-tap to like (animated heart overlay) | ✅ |
| Custom Snackbar for unimplemented actions (Comments, Share) | ✅ |
| Pull-to-refresh | ✅ |
| Animated top bar (hides on scroll down, reveals on scroll up) | ✅ |
| Network image caching (`cached_network_image`) | ✅ |
| Broken image + loading placeholder handling | ✅ |
| Dark-mode system UI overlay | ✅ |
| Bottom navigation bar | ✅ |

---

## 🏗️ Architecture

```
lib/
├── main.dart                         # App entry point, ProviderScope
├── models/
│   └── post_model.dart               # PostModel, UserModel, StoryModel
├── services/
│   └── post_repository.dart          # Data layer: mock data + 1.5s latency simulation
├── providers/
│   └── feed_provider.dart            # All Riverpod providers & state notifiers
├── widgets/
│   ├── shimmer/
│   │   └── feed_shimmer.dart         # Shimmer skeleton for posts + stories
│   ├── story/
│   │   └── story_tray.dart           # Horizontal stories tray
│   └── post/
│       ├── post_card.dart            # Full post card (header, media, actions, caption)
│       └── pinch_zoom_overlay.dart   # Pinch-to-Zoom with overlay + spring-back
└── screens/
    └── home_screen.dart              # Main feed screen, scroll handling, top/bottom nav
```

---

## 🧠 State Management: Riverpod

**Why Riverpod?**

- **Type-safe & compile-time verified** — no runtime provider lookup errors
- **No BuildContext needed** for reading state — cleaner separation of concerns
- **`StateNotifierProvider`** models complex state (FeedState, PostInteractionState) clearly and immutably
- **`FutureProvider`** for the stories fetch — auto-handles loading/error/data states
- **Scoped invalidation** — `ref.invalidate()` allows granular refresh without rebuilding the entire tree

**Providers at a glance:**

| Provider | Type | Purpose |
|---|---|---|
| `postRepositoryProvider` | `Provider` | Singleton repository |
| `storiesProvider` | `FutureProvider` | Stories with async loading |
| `feedProvider` | `StateNotifierProvider<FeedNotifier, FeedState>` | Posts, pagination, refresh |
| `postInteractionProvider` | `StateNotifierProvider<PostInteractionNotifier, PostInteractionState>` | Like/Save toggles |
| `viewedStoriesProvider` | `StateNotifierProvider<ViewedStoriesNotifier, Set<String>>` | Story viewed state |

---

## 🔁 Infinite Scroll

Pagination is triggered in `_HomeScreenState._onScroll()` via a `ScrollController`:

```dart
final triggerThreshold = _scrollController.position.maxScrollExtent - 1100;
if (offset >= triggerThreshold) {
  ref.read(feedProvider.notifier).fetchNextPage();
}
```

- 2 posts (~1100px) before the bottom → fetch next page of 10
- `isFetchingMore` flag prevents duplicate requests
- `hasReachedEnd` flag stops fetching after page 4 (50 posts total)
- A spinner + "You're all caught up" view handles the end state

---

## 🔍 Pinch-to-Zoom Implementation

`PinchZoomOverlay` (in `widgets/post/pinch_zoom_overlay.dart`) uses:

1. **`GestureDetector.onScaleStart/Update/End`** to capture multi-finger gestures
2. **`OverlayEntry`** to render the zoomed image *above* all other UI, so it visually lifts out of the list
3. **`AnimationController` + `Matrix4Tween`** for a smooth spring-back animation when the fingers are lifted
4. The original widget is **`Opacity(opacity: 0.0)`** while zooming, so the overlay appears seamlessly in-place

---

## ⚡ Performance

- `CachedNetworkImage` handles disk + memory LRU caching automatically
- `SliverList` with `SliverChildBuilderDelegate` for lazy rendering — off-screen widgets are not built
- `const` constructors used throughout stateless widgets
- `AnimatedSwitcher` for like/save icon transitions (avoids full rebuilds)
- `HapticFeedback` on interactions for tactile polish

---

## 🚀 How to Run

### Prerequisites

- Flutter SDK `>=3.0.0` ([install guide](https://flutter.dev/docs/get-started/install))
- An Android or iOS simulator / physical device

### Steps

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/instagram_feed.git
cd instagram_feed

# 2. Install dependencies
flutter pub get

# 3. Run on your device/simulator
flutter run

# 4. (Optional) Build release APK
flutter build apk --release
```

> **Note:** The app uses public Unsplash image URLs — no API key required. Ensure the device has internet access.

---

## 📦 Key Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_riverpod` | ^2.5.1 | State management |
| `cached_network_image` | ^3.3.1 | Network image caching |
| `shimmer` | ^3.0.0 | Loading skeleton effect |
| `smooth_page_indicator` | ^1.2.0 | Carousel dot indicator |
| `timeago` | ^3.7.0 | Human-readable timestamps |
| `uuid` | ^4.4.0 | Unique post/user IDs |

---

## 📝 Design Decisions & Trade-offs

1. **No bundled assets** — all images are loaded from Unsplash URLs, as required. `cached_network_image` ensures they are only downloaded once.
2. **`PostRepository` is synchronous mock** — production would swap this for a Dio/HTTP client returning real API data. The `Future` return type makes this a drop-in replacement.
3. **Interaction state is local** — `PostInteractionState` lives in memory. A production app would persist this to local storage (e.g., `shared_preferences` or `drift`) and sync with the backend.
4. **Pinch-to-Zoom uses OverlayEntry** — this is the closest to Instagram's native behavior, where the image "pops out" of the scroll view rather than clipping inside it.
