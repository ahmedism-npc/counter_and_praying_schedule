import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../models/demo_account.dart';
import '../providers/auth_provider.dart';

class LoginFormBottomSheet extends StatefulWidget {
  final String languageCode;

  const LoginFormBottomSheet({
    super.key,
    this.languageCode = 'id',
  });

  @override
  State<LoginFormBottomSheet> createState() => _LoginFormBottomSheetState();
}

class _LoginFormBottomSheetState extends State<LoginFormBottomSheet> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoCredentials(DemoAccount account) {
    setState(() {
      _emailController.text = account.email;
      _passwordController.text = DemoAccount.password;
      _errorMessage = null;
    });
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final isEn = widget.languageCode == 'en';
    final auth = context.read<AuthProvider>();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = isEn
            ? 'Email and password cannot be empty.'
            : 'Email dan kata sandi wajib diisi.';
      });
      return;
    }
    if (!auth.signInWithDemoAccount(email, password)) {
      setState(() {
        _errorMessage = isEn
            ? 'Invalid demo email or password.'
            : 'Email atau kata sandi akun demo salah.';
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEn
          ? 'Signed in as ${auth.roleLabel}.'
          : 'Berhasil masuk sebagai ${auth.roleLabel}.')),
    );
    Navigator.of(context).pop(true);
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEn = widget.languageCode == 'en';

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header Form Login
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_open, color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isEn ? 'Account Login Form' : 'Form Login Akun',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isEn
                  ? 'Choose a demo account to try the app.'
                  : 'Pilih akun demo untuk mencoba aplikasi.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade400 : Colors.black54,
              ),
            ),
            const SizedBox(height: 16),

            // Banner Pesan Kesalahan jika login gagal
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Input Email
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: isEn ? 'Email Address *' : 'Alamat Email *',
                hintText: DemoAccount.user.email,
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
            ),
            const SizedBox(height: 14),

            // Input Password
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: isEn ? 'Password *' : 'Kata Sandi (Password) *',
                hintText: isEn ? 'Enter password' : 'Masukkan password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
            ),
            const SizedBox(height: 14),

            Text(
              isEn
                  ? 'Demo accounts · Password ${DemoAccount.password}'
                  : 'Akun demo · Kata sandi ${DemoAccount.password}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final account in DemoAccount.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(account.roleLabel),
                subtitle: Text(account.email),
                trailing: TextButton(
                  onPressed: () => _fillDemoCredentials(account),
                  child: Text(isEn ? 'Autofill' : 'Isi Otomatis'),
                ),
              ),
            const SizedBox(height: 18),

            // Tombol Masuk / Login
            ElevatedButton(
              onPressed: _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                isEn ? 'Sign In' : 'Masuk',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
