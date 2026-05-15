import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/app_colors.dart';
import '../../config/app_page_route.dart';
import '../../providers/auth_provider.dart';
import '../../providers/song_provider.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/empty_state.dart';
import '../player/player_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<PlaylistProvider>().listenToPlaylists(uid);
      }
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thư viện'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _createPlaylistDialog(context),
            tooltip: 'Tạo playlist mới',
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Yêu thích'),
            Tab(text: 'Playlist'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildFavoritesTab(context),
          _buildPlaylistsTab(context),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab(BuildContext context) {
    return Consumer<SongProvider>(
      builder: (_, prov, __) {
        final favs = prov.getFavoriteSongs();

        if (favs.isEmpty) {
          return const EmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Chưa có bài hát yêu thích',
            subtitle: 'Nhấn ❤️ trên bất kỳ bài hát nào\nđể thêm vào đây',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: favs.length,
          itemBuilder: (ctx, i) => ListTile(
            onTap: () {
              ctx
                  .read<PlayerProvider>()
                  .playFromPlaylist(favs, initialIndex: i);
              Navigator.push(
                ctx,
                SlideUpRoute(page: const PlayerScreen()),
              );
            },
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: favs[i].coverUrl,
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
              favs[i].title,
              style: const TextStyle(color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              favs[i].artist,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  favs[i].durationFormatted,
                  style: const TextStyle(
                      color: AppColors.textHint, fontSize: 12),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.favorite_rounded,
                    color: AppColors.primary, size: 18),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaylistsTab(BuildContext context) {
    return Consumer<PlaylistProvider>(
      builder: (_, prov, __) {
        if (prov.playlists.isEmpty) {
          return EmptyState(
            icon: Icons.queue_music_rounded,
            title: 'Chưa có playlist nào',
            subtitle:
            'Tạo playlist đầu tiên của bạn\nvà thêm bài hát yêu thích',
            buttonLabel: 'Tạo playlist',
            onButtonTap: () => _createPlaylistDialog(context),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: prov.playlists.length,
          itemBuilder: (ctx, i) {
            final pl = prov.playlists[i];
            return ListTile(
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.queue_music_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              title: Text(
                pl.name,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              subtitle: Text(
                '${pl.songIds.length} bài hát',
                style:
                const TextStyle(color: AppColors.textSecondary),
              ),
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert,
                    color: AppColors.textSecondary),
                color: AppColors.darkCard,
                onSelected: (v) {
                  if (v == 'delete') prov.deletePlaylist(pl.id);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Xóa playlist',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _createPlaylistDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text(
          'Tạo playlist mới',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Tên playlist',
            hintStyle: const TextStyle(color: AppColors.textHint),
            filled: true,
            fillColor: AppColors.darkCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Hủy',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              final uid =
                  context.read<AuthProvider>().currentUser?.uid;
              if (uid != null) {
                await context.read<PlaylistProvider>().createPlaylist(
                  userId: uid,
                  name: name,
                );
              }
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
            ),
            child: const Text(
              'Tạo',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}