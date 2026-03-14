// lib/widgets/post/post_card.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../models/post_model.dart';
import '../../providers/feed_provider.dart';
import 'pinch_zoom_overlay.dart';

class PostCard extends ConsumerStatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Double-tap like animation
  late final AnimationController _likeAnimController;
  late final Animation<double> _likeAnimation;
  bool _showLikeHeart = false;

  @override
  void initState() {
    super.initState();
    _likeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _likeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _likeAnimController, curve: Curves.elasticOut),
    );
    _likeAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            setState(() => _showLikeHeart = false);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _likeAnimController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final isLiked =
        ref.read(postInteractionProvider.notifier).isLiked(widget.post.id);
    if (!isLiked) {
      ref.read(postInteractionProvider.notifier).toggleLike(widget.post.id);
      HapticFeedback.mediumImpact();
    }
    setState(() => _showLikeHeart = true);
    _likeAnimController.forward(from: 0);
  }

  void _showComingSoonSnackbar(String feature) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(
              '$feature is not available in this demo.',
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF262626),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final interaction = ref.watch(postInteractionProvider);
    final isLiked = interaction.likedPostIds.contains(widget.post.id);
    final isSaved = interaction.savedPostIds.contains(widget.post.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PostHeader(post: widget.post),
        _PostMedia(
          post: widget.post,
          pageController: _pageController,
          currentPage: _currentPage,
          showLikeHeart: _showLikeHeart,
          likeAnimation: _likeAnimation,
          onDoubleTap: _handleDoubleTap,
          onPageChanged: (page) => setState(() => _currentPage = page),
        ),
        _PostActions(
          post: widget.post,
          isLiked: isLiked,
          isSaved: isSaved,
          currentPage: _currentPage,
          onLike: () {
            ref
                .read(postInteractionProvider.notifier)
                .toggleLike(widget.post.id);
            HapticFeedback.lightImpact();
          },
          onComment: () => _showComingSoonSnackbar('Comments'),
          onShare: () => _showComingSoonSnackbar('Sharing'),
          onSave: () {
            ref
                .read(postInteractionProvider.notifier)
                .toggleSave(widget.post.id);
            HapticFeedback.lightImpact();
          },
        ),
        _PostCaption(
          post: widget.post,
          isLiked: isLiked,
          onCommentTap: () => _showComingSoonSnackbar('Comments'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ─── Post Header ─────────────────────────────────────────────────────────────

class _PostHeader extends StatelessWidget {
  final PostModel post;

  const _PostHeader({required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Avatar with story ring
          _AvatarWithRing(user: post.user),
          const SizedBox(width: 10),
          // Username + location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      post.user.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
                    ),
                    if (post.user.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified,
                          color: Color(0xFF0095F6), size: 13),
                    ],
                    if (post.isSponsored) ...[
                      const SizedBox(width: 4),
                      const Text(
                        '• Sponsored',
                        style: TextStyle(
                          color: Color(0xFF8E8E8E),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ],
                ),
                if (post.locationTag != null)
                  Text(
                    post.locationTag!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          // More options
          GestureDetector(
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.more_horiz, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarWithRing extends StatelessWidget {
  final UserModel user;

  const _AvatarWithRing({required this.user});

  @override
  Widget build(BuildContext context) {
    if (user.hasActiveStory) {
      return Container(
        width: 36,
        height: 36,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: user.hasViewedStory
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
          color: user.hasViewedStory ? const Color(0xFF3A3A3A) : null,
        ),
        child: Container(
          padding: const EdgeInsets.all(1.5),
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: _Avatar(url: user.avatarUrl, size: 28),
        ),
      );
    }
    return _Avatar(url: user.avatarUrl, size: 34);
  }
}

class _Avatar extends StatelessWidget {
  final String url;
  final double size;

  const _Avatar({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(color: const Color(0xFF2A2A2A)),
        errorWidget: (_, __, ___) => Container(
          color: const Color(0xFF2A2A2A),
          child: Icon(Icons.person, color: Colors.grey, size: size * 0.6),
        ),
      ),
    );
  }
}

// ─── Post Media ───────────────────────────────────────────────────────────────

class _PostMedia extends StatelessWidget {
  final PostModel post;
  final PageController pageController;
  final int currentPage;
  final bool showLikeHeart;
  final Animation<double> likeAnimation;
  final VoidCallback onDoubleTap;
  final ValueChanged<int> onPageChanged;

  const _PostMedia({
    required this.post,
    required this.pageController,
    required this.currentPage,
    required this.showLikeHeart,
    required this.likeAnimation,
    required this.onDoubleTap,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        GestureDetector(
          onDoubleTap: onDoubleTap,
          child: post.isCarousel
              ? _CarouselMedia(
                  post: post,
                  pageController: pageController,
                  onPageChanged: onPageChanged,
                )
              : _SingleMedia(imageUrl: post.imageUrls.first),
        ),
        // Double-tap heart
        if (showLikeHeart)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: likeAnimation,
              builder: (_, __) => Transform.scale(
                scale: likeAnimation.value,
                child: Opacity(
                  opacity: (1 - likeAnimation.value).clamp(0.0, 1.0) > 0.5
                      ? 1.0
                      : (1 - likeAnimation.value).clamp(0.0, 1.0) * 2,
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 90,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        // Carousel page indicator (dots)
        if (post.isCarousel)
          Positioned(
            bottom: 10,
            child: SmoothPageIndicator(
              controller: pageController,
              count: post.imageUrls.length,
              effect: const ExpandingDotsEffect(
                dotWidth: 6,
                dotHeight: 6,
                activeDotColor: Color(0xFF0095F6),
                dotColor: Color(0x993A3A3A),
                spacing: 4,
                expansionFactor: 2,
              ),
            ),
          ),
        // Carousel image count badge (top right)
        if (post.isCarousel)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${currentPage + 1}/${post.imageUrls.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SingleMedia extends StatelessWidget {
  final String imageUrl;

  const _SingleMedia({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return PinchZoomOverlay(
      child: AspectRatio(
        aspectRatio: 1,
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            color: const Color(0xFF1A1A1A),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFF3A3A3A)),
                ),
              ),
            ),
          ),
          errorWidget: (_, __, ___) => Container(
            color: const Color(0xFF1A1A1A),
            child: const Center(
              child: Icon(Icons.broken_image_outlined,
                  color: Color(0xFF3A3A3A), size: 40),
            ),
          ),
        ),
      ),
    );
  }
}

class _CarouselMedia extends StatelessWidget {
  final PostModel post;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;

  const _CarouselMedia({
    required this.post,
    required this.pageController,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: PageView.builder(
        controller: pageController,
        itemCount: post.imageUrls.length,
        onPageChanged: onPageChanged,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          return PinchZoomOverlay(
            child: CachedNetworkImage(
              imageUrl: post.imageUrls[index],
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              placeholder: (_, __) => Container(
                color: const Color(0xFF1A1A1A),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF3A3A3A)),
                    ),
                  ),
                ),
              ),
              errorWidget: (_, __, ___) => Container(
                color: const Color(0xFF1A1A1A),
                child: const Center(
                  child: Icon(Icons.broken_image_outlined,
                      color: Color(0xFF3A3A3A), size: 40),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Post Actions ─────────────────────────────────────────────────────────────

class _PostActions extends StatelessWidget {
  final PostModel post;
  final bool isLiked;
  final bool isSaved;
  final int currentPage;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  const _PostActions({
    required this.post,
    required this.isLiked,
    required this.isSaved,
    required this.currentPage,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          // Like
          _ActionButton(
            onTap: onLike,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: child,
              ),
              child: Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isLiked),
                color: isLiked ? const Color(0xFFED4956) : Colors.white,
                size: 27,
              ),
            ),
          ),
          // Comment
          _ActionButton(
            onTap: onComment,
            child: Image.asset(
              'assets/icons/comment.png',
              width: 24,
              height: 24,
              color: Colors.white,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.chat_bubble_outline,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          // Share / DM
          _ActionButton(
            onTap: onShare,
            child: const Icon(
              Icons.send_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),
          const Spacer(),
          // Carousel dot indicator (inline, only on non-carousel)
          // Save
          _ActionButton(
            onTap: onSave,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: child,
              ),
              child: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                key: ValueKey(isSaved),
                color: Colors.white,
                size: 27,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _ActionButton({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: child,
      ),
    );
  }
}

// ─── Post Caption & Metadata ──────────────────────────────────────────────────

class _PostCaption extends ConsumerWidget {
  final PostModel post;
  final bool isLiked;
  final VoidCallback onCommentTap;

  const _PostCaption({
    required this.post,
    required this.isLiked,
    required this.onCommentTap,
  });

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(count >= 10000 ? 0 : 1)}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interaction = ref.watch(postInteractionProvider);
    final isLikedNow = interaction.likedPostIds.contains(post.id);
    final adjustedLikes =
        post.likesCount + (isLikedNow ? 1 : 0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Likes count
          Text(
            '${_formatCount(adjustedLikes)} likes',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 4),
          // Caption
          if (post.caption != null && post.caption!.isNotEmpty)
            _ExpandableCaption(
              username: post.user.username,
              caption: post.caption!,
            ),
          const SizedBox(height: 4),
          // View comments
          if (post.commentsCount > 0)
            GestureDetector(
              onTap: onCommentTap,
              child: Text(
                'View all ${_formatCount(post.commentsCount)} comments',
                style: const TextStyle(
                  color: Color(0xFF8E8E8E),
                  fontSize: 13.5,
                ),
              ),
            ),
          const SizedBox(height: 3),
          // Timestamp
          Text(
            timeago.format(post.createdAt),
            style: const TextStyle(
              color: Color(0xFF8E8E8E),
              fontSize: 11,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableCaption extends StatefulWidget {
  final String username;
  final String caption;

  const _ExpandableCaption({
    required this.username,
    required this.caption,
  });

  @override
  State<_ExpandableCaption> createState() => _ExpandableCaptionState();
}

class _ExpandableCaptionState extends State<_ExpandableCaption> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return RichText(
      maxLines: _expanded ? null : 2,
      overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
      text: TextSpan(
        children: [
          TextSpan(
            text: '${widget.username} ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
            ),
          ),
          TextSpan(
            text: widget.caption,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (!_expanded)
            WidgetSpan(
              child: GestureDetector(
                onTap: () => setState(() => _expanded = true),
                child: const Text(
                  ' more',
                  style: TextStyle(
                    color: Color(0xFF8E8E8E),
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
