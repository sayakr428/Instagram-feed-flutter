// lib/widgets/story/story_tray.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/post_model.dart';
import '../../providers/feed_provider.dart';
import '../shimmer/feed_shimmer.dart';

class StoryTray extends ConsumerWidget {
  const StoryTray({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(storiesProvider);

    return storiesAsync.when(
      loading: () => const StoriesShimmer(),
      error: (_, __) => const SizedBox.shrink(),
      data: (stories) => _StoryList(stories: stories),
    );
  }
}

class _StoryList extends ConsumerWidget {
  final List<StoryModel> stories;

  const _StoryList({required this.stories});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewedStories = ref.watch(viewedStoriesProvider);

    return SizedBox(
      height: 108,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: stories.length,
        itemBuilder: (context, index) {
          final story = stories[index];
          final isViewed = viewedStories.contains(story.id);
          return _StoryItem(
            story: story,
            isViewed: isViewed,
            onTap: () {
              ref.read(viewedStoriesProvider.notifier).markViewed(story.id);
            },
          );
        },
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  final StoryModel story;
  final bool isViewed;
  final VoidCallback onTap;

  const _StoryItem({
    required this.story,
    required this.isViewed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (story.isYourStory)
              _YourStoryAvatar(avatarUrl: story.user.avatarUrl)
            else
              _StoryRing(
                avatarUrl: story.user.avatarUrl,
                isViewed: isViewed,
              ),
            const SizedBox(height: 5),
            SizedBox(
              width: 68,
              child: Text(
                story.isYourStory ? 'Your story' : story.user.username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryRing extends StatelessWidget {
  final String avatarUrl;
  final bool isViewed;

  const _StoryRing({required this.avatarUrl, required this.isViewed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isViewed
            ? null
            : const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xFFF9CE34),
                  Color(0xFFEE2A7B),
                  Color(0xFF6228D7),
                ],
              ),
        color: isViewed ? const Color(0xFF3A3A3A) : null,
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: Color(0xFF000000),
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: avatarUrl,
            width: 58,
            height: 58,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: const Color(0xFF2A2A2A)),
            errorWidget: (_, __, ___) => Container(
              color: const Color(0xFF2A2A2A),
              child: const Icon(Icons.person, color: Colors.grey, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}

class _YourStoryAvatar extends StatelessWidget {
  final String avatarUrl;

  const _YourStoryAvatar({required this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: avatarUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: const Color(0xFF2A2A2A)),
              errorWidget: (_, __, ___) => Container(
                color: const Color(0xFF2A2A2A),
                child: const Icon(Icons.person, color: Colors.grey, size: 30),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF0095F6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 14),
          ),
        ),
      ],
    );
  }
}
