import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/app_colors.dart';
import '../../providers/search_provider.dart';
import '../../providers/player_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            controller: _ctrl,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Tìm bài hát, ca sĩ...',
              prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
              suffixIcon: _ctrl.text.isNotEmpty
                  ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textHint),
                  onPressed: () {
                    _ctrl.clear();
                    context.read<SearchProvider>().clearResults();
                    setState(() {});
                  })
                  : null,
            ),
            onChanged: (q) {
              setState(() {});
              if (q.length >= 2) {
                context.read<SearchProvider>().search(q);
              } else {
                context.read<SearchProvider>().clearResults();
              }
            },
            onSubmitted: (q) {
              if (q.trim().isNotEmpty) {
                context.read<SearchProvider>().addToHistory(q.trim());
              }
            },
          ),
        ),
        Expanded(
          child: Consumer<SearchProvider>(
            builder: (ctx, search, _) {
              if (search.isLoading) {
                return const Center(child: CircularProgressIndicator(
                    color: AppColors.primary));
              }
              if (search.query.isEmpty) return _buildHistory(ctx, search);
              if (search.results.isEmpty) return _buildEmpty(search.query);
              return ListView.builder(
                itemCount: search.results.length,
                itemBuilder: (ctx, i) {
                  final song = search.results[i];
                  return ListTile(
                    onTap: () {
                      ctx.read<PlayerProvider>().playSong(song);
                      search.addToHistory(song.title);
                    },
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: song.coverUrl, width: 48, height: 48,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                            width: 48, height: 48, color: AppColors.darkCard,
                            child: const Icon(Icons.music_note,
                                color: AppColors.textHint)),
                      ),
                    ),
                    title: Text(song.title,
                        style: const TextStyle(color: AppColors.textPrimary)),
                    subtitle: Text(song.artist,
                        style: const TextStyle(color: AppColors.textSecondary)),
                    trailing: const Icon(Icons.play_circle_outline_rounded,
                        color: AppColors.textHint),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _buildHistory(BuildContext ctx, SearchProvider search) {
    if (search.history.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search, size: 64, color: AppColors.textHint),
          SizedBox(height: 16),
          Text('Tìm kiếm bài hát, ca sĩ...',
              style: TextStyle(color: AppColors.textSecondary)),
        ]),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Tìm kiếm gần đây',
              style: TextStyle(color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold, fontSize: 16)),
          TextButton(
            onPressed: () => search.clearHistory(),
            child: const Text('Xóa tất cả',
                style: TextStyle(color: AppColors.primary, fontSize: 13)),
          ),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: search.history.length,
          itemBuilder: (_, i) {
            final q = search.history[i];
            return ListTile(
              leading: const Icon(Icons.history, color: AppColors.textHint),
              title: Text(q, style: const TextStyle(color: AppColors.textPrimary)),
              trailing: IconButton(
                icon: const Icon(Icons.close, color: AppColors.textHint, size: 18),
                onPressed: () => search.removeFromHistory(q),
              ),
              onTap: () { _ctrl.text = q; search.search(q); setState(() {}); },
            );
          },
        ),
      ),
    ]);
  }

  Widget _buildEmpty(String q) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.music_off, size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      Text('Không tìm thấy "$q"',
          style: const TextStyle(color: AppColors.textPrimary,
              fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Thử từ khóa khác',
          style: TextStyle(color: AppColors.textSecondary)),
    ]),
  );
}