// lib/models/post_model.dart

class PostModel {
  final String id;
  final UserModel user;
  final List<String> imageUrls; // supports carousel
  final String? caption;
  final List<String> hashtags;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;
  final bool isSponsored;
  final String? locationTag;

  const PostModel({
    required this.id,
    required this.user,
    required this.imageUrls,
    this.caption,
    this.hashtags = const [],
    required this.likesCount,
    required this.commentsCount,
    required this.createdAt,
    this.isSponsored = false,
    this.locationTag,
  });

  bool get isCarousel => imageUrls.length > 1;

  PostModel copyWith({
    String? id,
    UserModel? user,
    List<String>? imageUrls,
    String? caption,
    List<String>? hashtags,
    int? likesCount,
    int? commentsCount,
    DateTime? createdAt,
    bool? isSponsored,
    String? locationTag,
  }) {
    return PostModel(
      id: id ?? this.id,
      user: user ?? this.user,
      imageUrls: imageUrls ?? this.imageUrls,
      caption: caption ?? this.caption,
      hashtags: hashtags ?? this.hashtags,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt ?? this.createdAt,
      isSponsored: isSponsored ?? this.isSponsored,
      locationTag: locationTag ?? this.locationTag,
    );
  }
}

class UserModel {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isVerified;
  final bool hasActiveStory;
  final bool hasViewedStory;

  const UserModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isVerified = false,
    this.hasActiveStory = false,
    this.hasViewedStory = false,
  });
}

class StoryModel {
  final String id;
  final UserModel user;
  final bool isYourStory;

  const StoryModel({
    required this.id,
    required this.user,
    this.isYourStory = false,
  });
}
