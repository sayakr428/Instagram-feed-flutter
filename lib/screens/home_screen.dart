// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/feed_provider.dart';
import '../widgets/post/post_card.dart';
import '../widgets/shimmer/feed_shimmer.dart';
import '../widgets/story/story_tray.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  bool _showTopBar = true;
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final direction = offset - _lastScrollOffset;

    // Hide/show top bar on scroll (like real Instagram)
    if (direction > 2 && _showTopBar) {
      setState(() => _showTopBar = false);
    } else if (direction < -2 && !_showTopBar) {
      setState(() => _showTopBar = true);
    }
    _lastScrollOffset = offset;

    // Infinite scroll: trigger when 2 posts from bottom
    // Each post is roughly 550px, so 2 posts = ~1100px
    final triggerThreshold =
        _scrollController.position.maxScrollExtent - 1100;
    if (offset >= triggerThreshold) {
      ref.read(feedProvider.notifier).fetchNextPage();
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(feedProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Animated top bar
            AnimatedSlide(
              offset: _showTopBar ? Offset.zero : const Offset(0, -1),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: AnimatedOpacity(
                opacity: _showTopBar ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: const _TopBar(),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: Colors.white,
                backgroundColor: const Color(0xFF1A1A1A),
                child: _FeedContent(scrollController: _scrollController),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

// ─── Top App Bar ──────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Create / Add icon (left)
          _TopBarIcon(
            icon: Icons.add_box_outlined,
            onTap: () {},
          ),

          // Instagram wordmark (center)
          Expanded(
            child: Center(
              child: Text(
                'Instagram',
                style: GoogleFonts.pacifico(
                  color: Colors.white,
                  fontSize: 28,
                  letterSpacing: -1.2,
                  shadows: const [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Right-side icon (likes only)
          _TopBarIcon(
            icon: Icons.favorite_border,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _TopBarIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int? badgeCount;

  const _TopBarIcon({
    required this.icon,
    required this.onTap,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            if (badgeCount != null && badgeCount! > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: const BoxDecoration(
                    color: Color(0xFFED4956),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      badgeCount! > 9 ? '9+' : '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Feed Content ─────────────────────────────────────────────────────────────

class _FeedContent extends ConsumerWidget {
  final ScrollController scrollController;

  const _FeedContent({required this.scrollController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedState = ref.watch(feedProvider);

    if (feedState.isLoading) {
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          _StorySection(),
          SizedBox(height: 8),
          _Divider(),
          FeedShimmer(),
        ],
      );
    }

    if (feedState.error != null && feedState.posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, color: Colors.grey, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Could not load feed',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.read(feedProvider.notifier).refresh(),
              child: const Text('Try again',
                  style: TextStyle(color: Color(0xFF0095F6))),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      controller: scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Stories tray
        const SliverToBoxAdapter(child: _StorySection()),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        const SliverToBoxAdapter(child: _Divider()),

        // Posts
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index >= feedState.posts.length) return null;
              return Column(
                children: [
                  PostCard(post: feedState.posts[index]),
                  const _Divider(),
                ],
              );
            },
            childCount: feedState.posts.length,
          ),
        ),

        // Pagination loader
        SliverToBoxAdapter(
          child: feedState.isFetchingMore
              ? const _PaginationLoader()
              : feedState.hasReachedEnd
                  ? const _EndOfFeed()
                  : const SizedBox(height: 80),
        ),
      ],
    );
  }
}

class _StorySection extends StatelessWidget {
  const _StorySection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8),
        StoryTray(),
        SizedBox(height: 8),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      color: const Color(0xFF262626),
    );
  }
}

class _PaginationLoader extends StatelessWidget {
  const _PaginationLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3A3A3A)),
          ),
        ),
      ),
    );
  }
}

class _EndOfFeed extends StatelessWidget {
  const _EndOfFeed();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(0, 24, 0, 48),
      child: Column(
        children: [
          Icon(Icons.check_circle_outline, color: Color(0xFF3A3A3A), size: 32),
          SizedBox(height: 8),
          Text(
            "You're all caught up",
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "You've seen all new posts from the past 3 days.",
            style: TextStyle(color: Color(0xFF8E8E8E), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────

class _BottomNav extends StatefulWidget {
  const _BottomNav();

  @override
  State<_BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<_BottomNav> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const profileDp =
        'https://media.licdn.com/dms/image/v2/D5603AQFUhmsyv_tdVw/profile-displayphoto-crop_800_800/B56ZreZz32K4AI-/0/1764667909347?e=1775088000&v=beta&t=9JG81AEiXq89_3G1zFpdwhABTtPM5MEKPBoxv7Swwxs';

    return Container(
      height: 50 + MediaQuery.of(context).padding.bottom,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Color(0xFF262626), width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavIcon(
            icon: _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
            isSelected: _selectedIndex == 0,
            onTap: () => setState(() => _selectedIndex = 0),
          ),
          _NavIcon(
            icon: _selectedIndex == 1 ? Icons.movie : Icons.movie_outlined,
            isSelected: _selectedIndex == 1,
            onTap: () => setState(() => _selectedIndex = 1),
          ),
          _NavIcon(
            icon: _selectedIndex == 2 ? Icons.send : Icons.send_outlined,
            isSelected: _selectedIndex == 2,
            onTap: () => setState(() => _selectedIndex = 2),
          ),
          _NavIcon(
            icon: Icons.search,
            isSelected: _selectedIndex == 3,
            onTap: () => setState(() => _selectedIndex = 3),
          ),
          // Profile avatar
          GestureDetector(
            onTap: () => setState(() => _selectedIndex = 4),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: _selectedIndex == 4
                    ? Border.all(color: Colors.white, width: 2)
                    : null,
              ),
              child: ClipOval(
                child: Image.network(
                  profileDp,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const CircleAvatar(
                    backgroundColor: Color(0xFF2A2A2A),
                    child: Icon(Icons.person, color: Colors.grey, size: 16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavIcon({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Colors.white, size: 27),
      ),
    );
  }
}
