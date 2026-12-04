// apps/mobile/lib/screens/home_screen.dart
// Header sapaan + omset hari ini, KPI (transaksi, stok menipis), dan tombol aksi cepat.
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';
import '../state/tab_nav.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tab_refresh.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeKpi {
  const _HomeKpi(this.revenue, this.tx, this.lowStock);
  final double revenue;
  final int tx;
  final int lowStock;
}

class _QuickAction {
  const _QuickAction(this.label, this.subtitle, this.emoji, this.tint, this.target);
  final String label;
  final String subtitle;
  final String emoji;
  final Color tint;
  final AppTab target;
}

const _actions = [
  _QuickAction('Transaksi baru', 'Mulai jualan', '🛒', AppColors.pastelSky, AppTab.kasir),
  _QuickAction('Stok masuk', 'Catat barang datang', '📦', AppColors.pastelIndigo, AppTab.stok),
  _QuickAction('Catat biaya', 'Pengeluaran toko', '💸', AppColors.pastelBlue, AppTab.pengeluaran),
  _QuickAction('Tanya Kopi', 'Asisten pintar', '🤖', AppColors.pastelCyan, AppTab.asisten),
];

class _HomeScreenState extends State<HomeScreen> with TabRefresh<HomeScreen> {
  _HomeKpi? _kpi;
  String? _error;

  @override
  AppTab get tab => AppTab.home;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Future<void> refresh() async {
    final repo = context.read<CoffeeRepository>();
    final today = jakartaDate();
    try {
      final results = await Future.wait([repo.revenueByDay(today, today), repo.ingredients()]);
      final daily = results[0] as List<RevenueByDay>;
      final ingredients = results[1] as List<Ingredient>;
      if (!mounted) return;
      setState(() {
        _error = null;
        _kpi = _HomeKpi(
          daily.isEmpty ? 0 : daily.first.revenue,
          daily.isEmpty ? 0 : daily.first.txCount,
          ingredients.where((i) => i.isLow).length,
        );
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _confirmLogout() async {
    final auth = context.read<AuthController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Text('👋', style: TextStyle(fontSize: 40)),
        title: const Text('Mau keluar?'),
        content: const Text('Sampai jumpa lagi! Anda perlu login ulang untuk berjualan.', textAlign: TextAlign.center),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger, minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true) await auth.signOut();
  }

  /// Sapaan sesuai jam WIB.
  String _greeting() {
    final hour = DateTime.now().toUtc().add(const Duration(hours: 7)).hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;
    final nav = context.read<TabNav>();
    final kpi = _kpi;
    final name = profile?.displayName ?? 'Barista';
    final lowStock = kpi?.lowStock ?? 0;
    final columns = MediaQuery.sizeOf(context).width >= 600 ? 4 : 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Hero(
                greeting: _greeting(),
                name: name,
                subtitle: '${profile?.role.label ?? 'Kasir'} · ${longDate(jakartaDate())}',
                revenue: kpi == null ? '…' : formatRupiah(kpi.revenue),
                scope: auth.isAdmin ? 'Seluruh toko' : 'Transaksi Anda',
                onLogout: _confirmLogout,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MessageBanner(message: _error),
                    Row(children: [
                      Expanded(
                        child: KpiTile(
                          label: 'Transaksi',
                          value: kpi == null ? '…' : '${kpi.tx}',
                          emoji: '🧾',
                          hint: 'hari ini',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: KpiTile(
                          label: 'Stok menipis',
                          value: kpi == null ? '…' : '$lowStock',
                          emoji: lowStock > 0 ? '⚠️' : '📦',
                          tint: lowStock > 0 ? AppColors.warningSoft : AppColors.skySoft,
                          valueColor: lowStock > 0 ? AppColors.warning : AppColors.navy,
                          hint: lowStock > 0 ? 'Cek tab Stok' : 'Semua aman',
                        ),
                      ),
                    ]),
                    const SizedBox(height: 22),
                    const SectionTitle('AKSI CEPAT', emoji: '✨'),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.15,
                      children: [
                        for (final a in _actions) _ActionCard(action: a, onTap: () => nav.go(a.target)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Semangat jualan hari ini! 💙',
                        textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.greeting,
    required this.name,
    required this.subtitle,
    required this.revenue,
    required this.scope,
    required this.onLogout,
  });

  final String greeting;
  final String name;
  final String subtitle;
  final String revenue;
  final String scope;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(children: [
        const Positioned.fill(child: Bubbles()),
        // Lambang Osaka Street samar sebagai watermark di pojok header.
        const Positioned(
          right: -18,
          top: 20,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.10,
              child: Image(image: AssetImage('assets/images/logo_mark_white.png'), height: 190),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Text(
                      name.isEmpty ? '☕' : name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.navy),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('$greeting,', style: const TextStyle(color: Color(0xCCFFFFFF), fontWeight: FontWeight.w600)),
                      Text('$name 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                    ]),
                  ),
                  IconButton(
                    onPressed: onLogout,
                    tooltip: 'Keluar',
                    icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  ),
                ]),
                const SizedBox(height: 6),
                Text(subtitle, style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12.5)),
                const SizedBox(height: 18),
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Omset hari ini',
                            style: TextStyle(color: Color(0xD9FFFFFF), fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(revenue,
                              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.skyLight.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(scope,
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    const EmojiBubble('💰', size: 56, color: Colors.white),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action, required this.onTap});

  final _QuickAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: action.tint,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              EmojiBubble(action.emoji, size: 46, color: Colors.white),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(action.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.navy)),
                Text(action.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
