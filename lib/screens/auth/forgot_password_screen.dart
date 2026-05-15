import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _sendReset() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendPasswordReset(_emailCtrl.text.trim());
    if (ok && mounted) setState(() => _sent = true);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMessage ?? 'Có lỗi xảy ra'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quên mật khẩu')),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: _sent ? _buildSuccessView() : _buildFormView(),
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lock_reset_rounded, size: 60, color: AppColors.primary),
        const SizedBox(height: 20),
        const Text('Đặt lại mật khẩu',
            style: TextStyle(color: AppColors.textPrimary,
                fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Nhập email đăng ký, chúng tôi sẽ gửi link đặt lại mật khẩu.',
            style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 32),
        CustomTextField(
          controller: _emailCtrl,
          label: 'Email',
          hint: 'your@email.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.isEmpty) return 'Vui lòng nhập email';
            if (!v.contains('@')) return 'Email không hợp lệ';
            return null;
          },
        ),
        const SizedBox(height: 24),
        Consumer<AuthProvider>(
          builder: (_, auth, __) => GradientButton(
            label: 'Gửi email đặt lại',
            isLoading: auth.isLoading,
            onPressed: _sendReset,
          ),
        ),
      ]),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.mark_email_read_rounded,
            size: 80, color: AppColors.primary),
        const SizedBox(height: 24),
        const Text('Email đã được gửi!',
            style: TextStyle(color: AppColors.textPrimary,
                fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text('Kiểm tra hộp thư ${_emailCtrl.text} và làm theo hướng dẫn.',
            style: const TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Quay lại đăng nhập'),
        ),
      ]),
    );
  }
}