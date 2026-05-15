import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/song_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (_, auth, __) {
          final user = auth.currentUser;
          if (user == null) return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));

          return CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                decoration: const BoxDecoration(gradient: AppColors.homeGradient),
                child: Column(children: [
                  Stack(children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary,
                      backgroundImage: user.photoUrl != null
                          ? NetworkImage(user.photoUrl!) : null,
                      child: user.photoUrl == null
                          ? Text(
                          user.displayName.substring(0, 1).toUpperCase(),
                          style: const TextStyle(color: Colors.white,
                              fontSize: 32, fontWeight: FontWeight.bold))
                          : null,
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: GestureDetector(
                        onTap: () => _editProfileSheet(context, auth),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle,
                            border: Border.all(color: AppColors.darkBg, width: 2),
                          ),
                          child: const Icon(Icons.edit, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Text(user.displayName,
                      style: const TextStyle(color: AppColors.textPrimary,
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(user.email,
                      style: const TextStyle(color: AppColors.textSecondary)),
                  if (user.bio != null && user.bio!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(user.bio!,
                        style: const TextStyle(color: AppColors.textHint, fontSize: 13),
                        textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 24),
                  Consumer2<SongProvider, PlaylistProvider>(
                    builder: (_, sp, pp, __) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(value: '${sp.favoriteIds.length}', label: 'Yêu thích'),
                        _Stat(value: '${pp.playlists.length}', label: 'Playlists'),
                        const _Stat(value: '0', label: 'Đang theo dõi'),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  _MenuItem(icon: Icons.edit_rounded, label: 'Chỉnh sửa hồ sơ',
                      onTap: () => _editProfileSheet(context, auth)),
                  _MenuItem(icon: Icons.history_rounded, label: 'Lịch sử nghe',
                      onTap: () {}),
                  _MenuItem(icon: Icons.settings_rounded, label: 'Cài đặt',
                      onTap: () {}),
                  _MenuItem(icon: Icons.help_outline_rounded, label: 'Trợ giúp',
                      onTap: () {}),
                  const SizedBox(height: 8),
                  _MenuItem(icon: Icons.logout_rounded, label: 'Đăng xuất',
                      iconColor: AppColors.error, textColor: AppColors.error,
                      onTap: () => _confirmLogout(context, auth)),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }

  void _editProfileSheet(BuildContext context, AuthProvider auth) {
    final nameCtrl = TextEditingController(text: auth.currentUser?.displayName);
    final bioCtrl  = TextEditingController(text: auth.currentUser?.bio);
    final photoCtrl = TextEditingController(text: auth.currentUser?.photoUrl);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Chỉnh sửa hồ sơ',
                  style: TextStyle(color: AppColors.textPrimary,
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(controller: nameCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: 'Tên hiển thị',
                      labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 12),
              TextField(controller: bioCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: 'Giới thiệu',
                      labelStyle: TextStyle(color: AppColors.textSecondary)),
                  maxLines: 2),
              const SizedBox(height: 12),
              TextField(controller: photoCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'URL ảnh đại diện',
                    labelStyle: TextStyle(color: AppColors.textSecondary),
                    hintText: 'https://...',
                    hintStyle: TextStyle(color: AppColors.textHint),
                  )),
              const SizedBox(height: 6),
              const Text(
                '💡 Dùng https://ui-avatars.com hoặc URL ảnh bất kỳ',
                style: TextStyle(color: AppColors.textHint, fontSize: 11),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await auth.updateProfile({
                      'displayName': nameCtrl.text.trim(),
                      'bio': bioCtrl.text.trim(),
                      'photoUrl': photoCtrl.text.trim().isNotEmpty
                          ? photoCtrl.text.trim()
                          : null,
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Lưu thay đổi',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Đăng xuất',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Bạn có chắc muốn đăng xuất?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); auth.signOut(); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: AppColors.textPrimary,
        fontSize: 22, fontWeight: FontWeight.bold)),
    Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
  ]);
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final Color textColor;
  const _MenuItem({
    required this.icon, required this.label, required this.onTap,
    this.iconColor = AppColors.textSecondary,
    this.textColor = AppColors.textPrimary,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: iconColor, size: 20),
    ),
    title: Text(label, style: TextStyle(color: textColor)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textHint, size: 20),
    onTap: onTap,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}