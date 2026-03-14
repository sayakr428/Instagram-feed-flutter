// lib/providers/feed_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_repository.dart';

// ─── Repository Provider ──────────────────────────────────────────────────────

final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepository();
});

// ─── Stories Provider ─────────────────────────────────────────────────────────

final storiesProvider = FutureProvider<List<StoryModel>>((ref) async {
  final repo = ref.read(postRepositoryProvider);
  return repo.fetchStories();
});

// ─── Feed State ───────────────────────────────────────────────────────────────

class FeedState {
  final List<PostModel> posts;
  final bool isLoading; // initial load
  final bool isFetchingMore; // pagination load
  final bool hasReachedEnd;
  final int currentPage;
  final String? error;

  const FeedState({
    this.posts = const [],
    this.isLoading = true,
    this.isFetchingMore = false,
    this.hasReachedEnd = false,
    this.currentPage = 0,
    this.error,
  });

  FeedState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? isFetchingMore,
    bool? hasReachedEnd,
    int? currentPage,
    String? error,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }
}

// ─── Feed Notifier ────────────────────────────────────────────────────────────

class FeedNotifier extends StateNotifier<FeedState> {
  final PostRepository _repository;

  FeedNotifier(this._repository) : super(const FeedState()) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final posts = await _repository.fetchPosts(page: 0);
      state = state.copyWith(
        posts: posts,
        isLoading: false,
        currentPage: 0,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> fetchNextPage() async {
    if (state.isFetchingMore || state.hasReachedEnd) return;

    state = state.copyWith(isFetchingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final newPosts = await _repository.fetchPosts(page: nextPage);

      // Simulate end of feed after 5 pages (50 posts)
      if (nextPage >= 4) {
        state = state.copyWith(
          posts: [...state.posts, ...newPosts],
          isFetchingMore: false,
          hasReachedEnd: true,
          currentPage: nextPage,
        );
      } else {
        state = state.copyWith(
          posts: [...state.posts, ...newPosts],
          isFetchingMore: false,
          currentPage: nextPage,
        );
      }
    } catch (e) {
      state = state.copyWith(isFetchingMore: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    state = const FeedState();
    await _loadInitial();
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  final repo = ref.read(postRepositoryProvider);
  return FeedNotifier(repo);
});

// ─── Post Interaction State ───────────────────────────────────────────────────

class PostInteractionState {
  final Set<String> likedPostIds;
  final Set<String> savedPostIds;

  const PostInteractionState({
    this.likedPostIds = const {},
    this.savedPostIds = const {},
  });

  PostInteractionState copyWith({
    Set<String>? likedPostIds,
    Set<String>? savedPostIds,
  }) {
    return PostInteractionState(
      likedPostIds: likedPostIds ?? this.likedPostIds,
      savedPostIds: savedPostIds ?? this.savedPostIds,
    );
  }
}

class PostInteractionNotifier extends StateNotifier<PostInteractionState> {
  PostInteractionNotifier() : super(const PostInteractionState());

  void toggleLike(String postId) {
    final liked = Set<String>.from(state.likedPostIds);
    if (liked.contains(postId)) {
      liked.remove(postId);
    } else {
      liked.add(postId);
    }
    state = state.copyWith(likedPostIds: liked);
  }

  void toggleSave(String postId) {
    final saved = Set<String>.from(state.savedPostIds);
    if (saved.contains(postId)) {
      saved.remove(postId);
    } else {
      saved.add(postId);
    }
    state = state.copyWith(savedPostIds: saved);
  }

  bool isLiked(String postId) => state.likedPostIds.contains(postId);
  bool isSaved(String postId) => state.savedPostIds.contains(postId);
}

final postInteractionProvider =
    StateNotifierProvider<PostInteractionNotifier, PostInteractionState>((ref) {
  return PostInteractionNotifier();
});

// ─── Viewed Stories State ─────────────────────────────────────────────────────

class ViewedStoriesNotifier extends StateNotifier<Set<String>> {
  ViewedStoriesNotifier() : super({});

  void markViewed(String storyId) {
    state = {...state, storyId};
  }

  bool isViewed(String storyId) => state.contains(storyId);
}

final viewedStoriesProvider =
    StateNotifierProvider<ViewedStoriesNotifier, Set<String>>((ref) {
  return ViewedStoriesNotifier();
});
