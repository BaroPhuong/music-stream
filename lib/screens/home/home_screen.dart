import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../config/app_colors.dart';
import '../../config/app_page_route.dart';
import '../../models/album_model.dart';
import '../../models/song_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/song_provider.dart';
import '../../providers/player_provider.dart';
import '../../services/recently_played_service.dart';
import '../../widgets/song_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/empty_state.dart';
import '../player/player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _genres = [
    'Tất cả', 'Pop', 'Rap', 'R&B', 'EDM', 'Ballad', 'Rock',
  ];
  String _selectedGenre = 'Tất cả';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final songProv = context.read<SongProvider>();
      final authProv = context.read<AuthProvider>();
      songProv.loadHomeData();
      if (authProv.currentUser != null) {
        songProv.listenToFavorites(authProv.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SongProvider>(
      builder: (_, songProv, __) {
        if (songProv.isLoading) return const HomeShimmer();
        if (songProv.error != null) return _buildError(songProv);

        return CustomScrollView(
          slivers: [
            _buildAppBar(context),
            SliverToBoxAdapter(child: _buildGreeting(context)),
            SliverToBoxAdapter(child: _buildFeaturedBanner()),
            SliverToBoxAdapter(child: _buildGenreChips()),
            SliverToBoxAdapter(child: _buildRecentlyPlayed()),
            SliverToBoxAdapter(
              child: _buildSectionTitle('🔥 Nổi bật tuần này'),
            ),
            SliverToBoxAdapter(
              child: _buildPopularList(songProv.popularSongs),
            ),
            SliverToBoxAdapter(child: _buildSectionTitle('💿 Album mới')),
            SliverToBoxAdapter(child: _buildAlbumList(songProv.newAlbums)),
            SliverToBoxAdapter(
              child: _buildSectionTitle('🎵 Tất cả bài hát'),
            ),
            _buildAllSongs(songProv),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: AppColors.darkBg,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.music_note, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Text(
            'MusicStream',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded,
              color: AppColors.textPrimary),
          onPressed: () {},
        ),
        Consumer<AuthProvider>(
          builder: (_, auth, __) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              backgroundImage: auth.currentUser?.photoUrl != null
                  ? NetworkImage(auth.currentUser!.photoUrl!)
                  : null,
              child: auth.currentUser?.photoUrl == null
                  ? Text(
                auth.currentUser?.displayName
                    .substring(0, 1)
                    .toUpperCase() ??
                    'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Chào buổi sáng ☀️'
        : hour < 18
        ? 'Chào buổi chiều 🌤️'
        : 'Chào buổi tối 🌙';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Consumer<AuthProvider>(
        builder: (_, auth, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            Text(
              auth.currentUser?.displayName ?? 'Bạn',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1DB954), Color(0xFF0E6B30), Color(0xFF121212)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Positioned(
              right: 30,
              bottom: -30,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04),
                ),
              ),
            ),
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '🎉 Playlist của ngày',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Top Hits Vietnam',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '50 bài hát · Cập nhật hàng tuần',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: const Text(
                        'Phát ngay',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 38),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreChips() {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: SizedBox(
        height: 38,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: _genres.length,
          itemBuilder: (_, i) {
            final selected = _genres[i] == _selectedGenre;
            return GestureDetector(
              onTap: () => setState(() => _selectedGenre = _genres[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.darkCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textHint.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  _genres[i],
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: selected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRecentlyPlayed() {
    return FutureBuilder<List<SongModel>>(
      future: RecentlyPlayedService.getAll(),
      builder: (context, snapshot) {
        final songs = snapshot.data ?? [];
        if (songs.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('🕐 Nghe gần đây'),
            SizedBox(
              height: 78,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: songs.length,
                itemBuilder: (ctx, i) => GestureDetector(
                  onTap: () {
                    ctx.read<PlayerProvider>().playFromPlaylist(
                      songs,
                      initialIndex: i,
                    );
                    Navigator.push(
                      ctx,
                      SlideUpRoute(page: const PlayerScreen()),
                    );
                  },
                  child: Container(
                    width: 220,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: songs[i].coverUrl,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              width: 48,
                              height: 48,
                              color: AppColors.darkBg,
                              child: const Icon(Icons.music_note,
                                  color: AppColors.textHint),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                songs[i].title,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                songs[i].artist,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.play_circle_filled_rounded,
                          color: AppColors.primary,
                          size: 26,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPopularList(List<SongModel> songs) {
    if (songs.isEmpty) return const SizedBox();
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: songs.length,
        itemBuilder: (ctx, i) => SongCard(
          song: songs[i],
          onTap: () {
            ctx
                .read<PlayerProvider>()
                .playFromPlaylist(songs, initialIndex: i);
            Navigator.push(ctx, SlideUpRoute(page: const PlayerScreen()));
          },
        ),
      ),
    );
  }

  Widget _buildAlbumList(List<AlbumModel> albums) {
    if (albums.isEmpty) return const SizedBox();
    return SizedBox(
      height: 175,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: albums.length,
        itemBuilder: (_, i) {
          final a = albums[i];
          return Container(
            width: 140,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: a.coverUrl,
                    width: 140,
                    height: 120,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      width: 140,
                      height: 120,
                      color: AppColors.darkCard,
                      child: const Icon(Icons.album,
                          color: AppColors.textHint, size: 40),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  a.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  a.artist,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAllSongs(SongProvider songProv) {
    final songs = songProv.allSongs;
    if (songs.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.music_off_rounded,
          title: 'Chưa có bài hát nào',
          subtitle: 'Thêm bài hát vào Firestore để bắt đầu',
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (ctx, i) => AnimationConfiguration.staggeredList(
          position: i,
          duration: const Duration(milliseconds: 400),
          child: SlideAnimation(
            verticalOffset: 40,
            child: FadeInAnimation(
              child: _SongTile(
                song: songs[i],
                isFavorite: songProv.isFavorite(songs[i].id),
                onTap: () {
                  ctx
                      .read<PlayerProvider>()
                      .playFromPlaylist(songs, initialIndex: i);
                  Navigator.push(
                      ctx, SlideUpRoute(page: const PlayerScreen()));
                },
                onFav: () {
                  final uid =
                      ctx.read<AuthProvider>().currentUser?.uid;
                  if (uid != null) {
                    songProv.toggleFavorite(uid, songs[i].id);
                  }
                },
              ),
            ),
          ),
        ),
        childCount: songs.length,
      ),
    );
  }

  Widget _buildError(SongProvider prov) {
    return EmptyState(
      icon: Icons.wifi_off_rounded,
      title: 'Không thể tải dữ liệu',
      subtitle: 'Kiểm tra kết nối mạng và thử lại',
      buttonLabel: 'Thử lại',
      onButtonTap: () => prov.loadHomeData(),
    );
  }
}

class _SongTile extends StatelessWidget {
  final SongModel song;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFav;

  const _SongTile({
    required this.song,
    required this.isFavorite,
    required this.onTap,
    required this.onFav,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: song.coverUrl,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => Container(
            width: 52,
            height: 52,
            color: AppColors.darkCard,
            child: const Icon(Icons.music_note,
                color: AppColors.textHint),
          ),
        ),
      ),
      title: Text(
        song.title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        song.artist,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onFav,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                color: isFavorite
                    ? AppColors.primary
                    : AppColors.textHint,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            song.durationFormatted,
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}