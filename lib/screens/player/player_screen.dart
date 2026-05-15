import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import '../../config/app_colors.dart';
import '../../providers/player_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/song_provider.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {

  late final AnimationController _rotateCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void initState() {
    super.initState();
    final player = context.read<PlayerProvider>();
    if (player.isPlaying) _rotateCtrl.repeat();
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    super.dispose();
  }

  void _syncAnimation(bool isPlaying) {
    if (isPlaying) {
      if (!_rotateCtrl.isAnimating) _rotateCtrl.repeat();
    } else {
      _rotateCtrl.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, player, _) {
        _syncAnimation(player.isPlaying);

        final song = player.currentSong;
        if (song == null) return const SizedBox();

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.playerGradient,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 24),

                    _buildRotatingAlbumArt(song.coverUrl),
                    const SizedBox(height: 32),

                    _buildSongInfo(context, player, song),
                    const SizedBox(height: 28),

                    _buildProgressBar(player),
                    const SizedBox(height: 24),

                    _buildControls(context, player),
                    const SizedBox(height: 20),

                    _buildExtraControls(context, player),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 32,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        const Text(
          'ĐANG PHÁT',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.more_horiz_rounded,
            size: 28,
            color: AppColors.textPrimary,
          ),
          onPressed: () => _showOptions(context),
        ),
      ],
    );
  }

  Widget _buildRotatingAlbumArt(String coverUrl) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 290,
            height: 290,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.darkCard,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),

          RotationTransition(
            turns: _rotateCtrl,
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: NetworkImage(coverUrl),
                  fit: BoxFit.cover,
                  onError: (_, __) {},
                ),
              ),
              child: coverUrl.isEmpty
                  ? Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.darkCard,
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  color: AppColors.textHint,
                  size: 80,
                ),
              )
                  : null,
            ),
          ),

          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.darkBg,
              border: Border.all(
                color: AppColors.darkCard,
                width: 4,
              ),
            ),
          ),

          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongInfo(
      BuildContext context,
      PlayerProvider player,
      dynamic song,
      ) {
    return Consumer2<AuthProvider, SongProvider>(
      builder: (_, auth, songProv, __) {
        final isFav = songProv.isFavorite(song.id);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    song.artist,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: () {
                final uid = auth.currentUser?.uid;
                if (uid != null) {
                  songProv.toggleFavorite(uid, song.id);
                }
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(isFav),
                  color:
                  isFav ? AppColors.primary : AppColors.textSecondary,
                  size: 28,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProgressBar(PlayerProvider player) {
    return ProgressBar(
      progress: player.position,
      total: player.duration,
      progressBarColor: AppColors.primary,
      thumbColor: AppColors.primary,
      baseBarColor: AppColors.darkCard,
      bufferedBarColor: AppColors.textHint,
      thumbRadius: 7,
      barHeight: 4,
      timeLabelTextStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
      ),
      onSeek: player.seekTo,
    );
  }

  Widget _buildControls(BuildContext context, PlayerProvider player) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: Icon(
            Icons.shuffle_rounded,
            color: player.isShuffleOn
                ? AppColors.primary
                : AppColors.textSecondary,
            size: 24,
          ),
          onPressed: player.toggleShuffle,
        ),

        IconButton(
          icon: const Icon(Icons.skip_previous_rounded),
          color: AppColors.textPrimary,
          iconSize: 44,
          onPressed: player.previousSong,
        ),

        GestureDetector(
          onTap: player.togglePlayPause,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: player.isLoading
                ? const Padding(
              padding: EdgeInsets.all(18),
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Icon(
              player.isPlaying
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),

        IconButton(
          icon: const Icon(Icons.skip_next_rounded),
          color: AppColors.textPrimary,
          iconSize: 44,
          onPressed: player.nextSong,
        ),

        IconButton(
          icon: Icon(
            player.loopMode == LoopMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: player.loopMode != LoopMode.off
                ? AppColors.primary
                : AppColors.textSecondary,
            size: 24,
          ),
          onPressed: player.cycleLoopMode,
        ),
      ],
    );
  }

  Widget _buildExtraControls(BuildContext context, PlayerProvider player) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.queue_music_rounded, size: 22),
          color: AppColors.textSecondary,
          onPressed: () => _showQueue(context, player),
        ),
        IconButton(
          icon: const Icon(Icons.playlist_add_rounded, size: 22),
          color: AppColors.textSecondary,
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.share_rounded, size: 22),
          color: AppColors.textSecondary,
          onPressed: () {},
        ),
      ],
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textHint,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.playlist_add,
                color: AppColors.textPrimary),
            title: const Text('Thêm vào playlist',
                style: TextStyle(color: AppColors.textPrimary)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.share, color: AppColors.textPrimary),
            title: const Text('Chia sẻ bài hát',
                style: TextStyle(color: AppColors.textPrimary)),
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showQueue(BuildContext context, PlayerProvider player) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textHint,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Hàng chờ (${player.queue.length} bài)',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: player.queue.length,
              itemBuilder: (_, i) {
                final s = player.queue[i];
                final isCurrent = s.id == player.currentSong?.id;
                return ListTile(
                  leading: Icon(
                    isCurrent
                        ? Icons.volume_up_rounded
                        : Icons.music_note_rounded,
                    color: isCurrent
                        ? AppColors.primary
                        : AppColors.textHint,
                  ),
                  title: Text(
                    s.title,
                    style: TextStyle(
                      color: isCurrent
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    s.artist,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}