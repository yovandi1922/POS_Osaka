// apps/admin/lib/pages/login_page.dart
// Form email/password; setelah login role dicek — akun kasir ditolak (lihat AdminSession).
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/admin_session.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _loading = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Email dan password wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AdminSession>().signIn(_email.text, _password.text);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = context.watch<AdminSession>().notice;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.skySoft, Colors.white, AppColors.primarySoft],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(children: [
          const Positioned(top: -80, right: -60, child: _Blob(size: 280, color: Color(0x4D7DD3FC))),
          const Positioned(top: 160, left: -70, child: _Blob(size: 170, color: Color(0x332563EB))),
          const Positioned(bottom: -90, right: 80, child: _Blob(size: 240, color: Color(0x2E1E3A8A))),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  children: [
                    Image.asset('assets/images/logo_osaka.png', height: 150, semanticLabel: 'Logo Osaka Street'),
                    const SizedBox(height: 14),
                    const Text('Coffee POS Admin',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.navy)),
                    const SizedBox(height: 2),
                    const Text('Halo, Owner! Pantau tokomu dari sini ☁️',
                        textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 15)),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.hairline),
                        boxShadow: AppShadows.soft,
                      ),
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            NoticeBanner(message: _error ?? notice),
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) => _passwordFocus.requestFocus(),
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'owner@coffeeshop.id',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _password,
                              focusNode: _passwordFocus,
                              obscureText: !_showPassword,
                              autofillHints: const [AutofillHints.password],
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _showPassword ? 'Sembunyikan password' : 'Tampilkan password',
                                  onPressed: () => setState(() => _showPassword = !_showPassword),
                                  icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 20),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: _loading ? null : AppGradients.header,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: _loading ? null : AppShadows.soft,
                              ),
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  minimumSize: const Size(48, 50),
                                ),
                                onPressed: _loading ? null : _submit,
                                child: _loading
                                    ? const SizedBox(
                                        width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                                    : const Text('Masuk'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Khusus owner & admin · Kasir pakai aplikasi HP 📱',
                        textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
                  ],
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      );
}
