// lib/services/post_repository.dart

import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/post_model.dart';

const _uuid = Uuid();

/// High-quality public image URLs grouped by theme.
/// Using Unsplash for consistent, high-res photos.
const _imagePool = [
  // Nature / Landscape
  'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1080&q=80',
  'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=1080&q=80',
  'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1080&q=80',
  'https://images.unsplash.com/photo-1518173946687-a4c8892bbd9f?w=1080&q=80',
  'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=1080&q=80',
  // Architecture / Urban
  'https://images.unsplash.com/photo-1486325212027-8081e485255e?w=1080&q=80',
  'https://images.unsplash.com/photo-1480714378408-67cf0d13bc1b?w=1080&q=80',
  'https://images.unsplash.com/photo-1449824913935-59a10b8d2000?w=1080&q=80',
  // Food
  'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=1080&q=80',
  'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=1080&q=80',
  'https://images.unsplash.com/photo-1476224203421-9ac39bcb3327?w=1080&q=80',
  // Portrait / People
  'https://images.unsplash.com/photo-1529665253569-6d01c0eaf7b6?w=1080&q=80',
  'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=1080&q=80',
  'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=1080&q=80',
  // Lifestyle / Travel
  'https://images.unsplash.com/photo-1488085061387-422e29b40080?w=1080&q=80',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=1080&q=80',
  'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1080&q=80',
  // Aesthetic / Art
  'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=1080&q=80',
  'https://images.unsplash.com/photo-1512207736890-6ffed8a84e8d?w=1080&q=80',
  'https://images.unsplash.com/photo-1542831371-29b0f74f9713?w=1080&q=80',
];

const _avatarPool = [
  'https://media.licdn.com/dms/image/v2/D5603AQFUhmsyv_tdVw/profile-displayphoto-crop_800_800/B56ZreZz32K4AI-/0/1764667909347?e=1775088000&v=beta&t=9JG81AEiXq89_3G1zFpdwhABTtPM5MEKPBoxv7Swwxs',
  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
  'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=200&q=80',
  'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&q=80',
  'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&q=80',
  'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&q=80',
  'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&q=80',
  'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&q=80',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&q=80',
  'https://images.unsplash.com/photo-1521119989659-a83eee488004?w=200&q=80',
];

const _usernames = [
  'sayak.roy', 'rahul.sharma', 'priya.kapoor', 'arjun.verma',
  'ananya.singh', 'vikas.patel', 'kavita.jain', 'rohit.mehra',
  'isha.gupta', 'aman.kumar', 'neha.bansal', 'siddharth.das',
  'meera.chopra', 'karan.malhotra', 'divya.agarwal',
];

const _captions = [
  'Lost in the mountains, found myself. 🏔️',
  'Golden hour never disappoints ✨ #sunset #photography',
  'Sometimes you need to slow down to see the beauty around you 🌿',
  'Chasing light, capturing moments 📸 #photographer',
  'The world is full of magic if you know where to look ✨',
  'Another day, another adventure 🌍 #travel #explore',
  'Coffee, camera, and a good playlist. That\'s all I need ☕',
  'Not all those who wander are lost 🧭 #wanderlust',
  'Weekend mood loading... 🌊 #beach #summer',
  'Architecture is frozen music 🏛️ #architecture #design',
  'Food is the universal language 🍜 #foodie #cuisine',
  'City lights and late nights 🌃 #urban #citylife',
  null, // some posts have no caption
  'Grateful for every sunrise 🌅',
  'Less is more. 🤍 #minimalism',
];

const _locations = [
  null, 'Santorini, Greece', 'Tokyo, Japan', 'New York, USA',
  'Paris, France', 'Bali, Indonesia', 'Amalfi Coast, Italy',
  'Kyoto, Japan', null, 'London, UK', null, 'Dubai, UAE',
];

class PostRepository {
  static const int _pageSize = 10;

  /// Fetches the initial page of posts with a simulated 1.5s network delay.
  Future<List<PostModel>> fetchPosts({int page = 0}) async {
    // Simulate network latency (1.5s as required)
    await Future.delayed(const Duration(milliseconds: 1500));
    return _generatePosts(page: page, count: _pageSize);
  }

  /// Fetches stories (also simulates latency).
  Future<List<StoryModel>> fetchStories() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _generateStories();
  }

  List<PostModel> _generatePosts({required int page, required int count}) {
    final posts = <PostModel>[];
    final offset = page * count;

    for (int i = 0; i < count; i++) {
      final idx = (offset + i);
      final userIdx = idx % _usernames.length;
      final captionIdx = idx % _captions.length;
      final locationIdx = idx % _locations.length;
      final avatarIdx = idx % _avatarPool.length;

      // Determine if carousel (every 4th post is a carousel)
      final isCarousel = (idx % 4 == 3);
      final List<String> images;
      if (isCarousel) {
        final startImg = (idx * 2) % _imagePool.length;
        images = [
          _imagePool[startImg % _imagePool.length],
          _imagePool[(startImg + 3) % _imagePool.length],
          _imagePool[(startImg + 7) % _imagePool.length],
        ];
      } else {
        images = [_imagePool[idx % _imagePool.length]];
      }

      posts.add(PostModel(
        id: _uuid.v4(),
        user: UserModel(
          id: _uuid.v4(),
          username: _usernames[userIdx],
          avatarUrl: _avatarPool[avatarIdx],
          isVerified: idx % 5 == 0,
          hasActiveStory: idx % 3 != 0,
          hasViewedStory: idx % 6 == 0,
        ),
        imageUrls: images,
        caption: _captions[captionIdx],
        likesCount: 1000 + (idx * 347 % 49000),
        commentsCount: 50 + (idx * 83 % 2000),
        createdAt: DateTime.now().subtract(Duration(
          hours: idx * 3 + (idx % 7),
          minutes: idx * 13 % 60,
        )),
        isSponsored: idx % 7 == 2,
        locationTag: _locations[locationIdx],
      ));
    }
    return posts;
  }

  List<StoryModel> _generateStories() {
    final stories = <StoryModel>[];

    // "Your story" first
    stories.add(const StoryModel(
      id: 'your_story',
      user: UserModel(
        id: 'current_user',
        username: 'your_story',
        avatarUrl: 'https://media.licdn.com/dms/image/v2/D5603AQFUhmsyv_tdVw/profile-displayphoto-crop_800_800/B56ZreZz32K4AI-/0/1764667909347?e=1775088000&v=beta&t=9JG81AEiXq89_3G1zFpdwhABTtPM5MEKPBoxv7Swwxs',
        hasActiveStory: false,
      ),
      isYourStory: true,
    ));

    for (int i = 0; i < 14; i++) {
      // Start stories from the second username so the first username remains your own
      // (used in the feed's first post) and doesn't appear as a different user.
      final userIdx = (i + 1) % _usernames.length;
      final avatarIdx = (i + 1) % _avatarPool.length;
      stories.add(StoryModel(
        id: _uuid.v4(),
        user: UserModel(
          id: _uuid.v4(),
          username: _usernames[userIdx],
          avatarUrl: _avatarPool[avatarIdx],
          hasActiveStory: true,
          hasViewedStory: i > 4,
        ),
      ));
    }
    return stories;
  }
}
