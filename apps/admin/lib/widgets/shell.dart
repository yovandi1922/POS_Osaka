// apps/admin/lib/widgets/shell.dart
// Layout dashboard: sidebar (Dashboard, AI, Transaksi, Menu, Stok, Pengeluaran, Laporan, Prediksi, Pengguna, Logout).
// Layar lebar → sidebar permanen; layar sempit → drawer. Gaya "Sky Café": gradien biru tua + menu berbentuk pil.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../state/admin_session.dart';
import '../theme.dart';
import 'common.dart';

class _NavItem {
  const _NavItem(this.path, this.label, this.icon);
  final String path;
  final String label;
  final IconData icon;
}

const _nav = [
  _NavItem('/dashboard', 'Dashboard', Icons.space_dashboard_rounded),
  _NavItem('/chat', 'Asisten AI', Icons.smart_toy_rounded),
  _NavItem('/transactions', 'Transaksi', Icons.receipt_long_rounded),
  _NavItem('/menu', 'Menu', Icons.local_cafe_rounded),
  _NavItem('/ingredients', 'Stok Bahan', Icons.inventory_2_rounded),
  _NavItem('/expenses', 'Pengeluaran', Icons.account_balance_wallet_rounded),
  _NavItem('/reports', 'Laporan', Icons.bar_chart_rounded),
  _NavItem('/predictions', 'Prediksi', Icons.auto_graph_rounded),
  _NavItem('/users', 'Pengguna', Icons.group_rounded),
];

class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final sidebar = _Sidebar(location: location, closeOnTap: !wide);
    if (wide) {
      return Scaffold(body: Row(children: [sidebar, Expanded(child: child)]));
    }
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
        flexibleSpace: const DecoratedBox(decoration: BoxDecoration(gradient: AppGradients.header), child: Bubbles()),
        title: const Row(children: [
          Image(image: AssetImage('assets/images/logo_mark_white.png'), height: 30, semanticLabel: 'Logo Osaka Street'),
          SizedBox(width: 10),
          Text('Osaka Street', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
        ]),
      ),
      drawer: Drawer(backgroundColor: AppColors.navy, child: sidebar),
      body: child,
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.location, required this.closeOnTap});

  final String location;
  final bool closeOnTap;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AdminSession>();
    final profile = session.profile;
    final name = profile?.displayName ?? '-';
    return Container(
      width: 250,
      decoration: const BoxDecoration(gradient: AppGradients.sidebar),
      child: Stack(children: [
        const Positioned.fill(child: Bubbles()),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 22, 18, 18),
                child: Row(children: [
                  Image(image: AssetImage('assets/images/logo_mark_white.png'), height: 48, semanticLabel: 'Logo Osaka Street'),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Osaka Street',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                      Text('Coffee POS · Admin ✨',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.skyPale, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ]),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final item in _nav)
                      _NavTile(
                        item: item,
                        active: location.startsWith(item.path),
                        onTap: () {
                          if (closeOnTap) Navigator.of(context).pop();
                          context.go(item.path);
                        },
                      ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Row(children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: Colors.white,
                    child: Text(
                      name.isEmpty || name == '-' ? '☕' : name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.navy),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      Text(profile?.role.label ?? '',
                          style: const TextStyle(color: AppColors.skyPale, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Logout',
                    onPressed: () => context.read<AdminSession>().signOut(),
                    icon: const Icon(Icons.logout_rounded, color: AppColors.skyPale, size: 20),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.active, required this.onTap});

  final _NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.navy : AppColors.skyPale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          hoverColor: Colors.white.withValues(alpha: 0.08),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(children: [
              Icon(item.icon, size: 20, color: active ? AppColors.primary : fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(item.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontWeight: active ? FontWeight.w900 : FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
