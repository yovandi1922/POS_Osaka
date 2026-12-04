// apps/mobile/lib/screens/pos_screen.dart
// Pil kategori horizontal, grid menu 2 kolom (emoji otomatis), tap = tambah ke keranjang,
// bar keranjang mengambang berisi total + tombol Bayar.
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/cart.dart';
import '../state/tab_nav.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tab_refresh.dart';
import 'checkout_screen.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> with TabRefresh<PosScreen> {
  List<MenuCategory> _categories = [];
  List<MenuItem> _items = [];
  String? _activeCategory; // null = semua
  bool _loading = true;
  String? _error;

  @override
  AppTab get tab => AppTab.kasir;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Future<void> refresh() async {
    final repo = context.read<CoffeeRepository>();
    try {
      final results = await Future.wait([repo.categories(), repo.menuItems(activeOnly: true)]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<MenuCategory>;
        _items = results[1] as List<MenuItem>;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e);
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final visible = _activeCategory == null ? _items : _items.where((i) => i.categoryId == _activeCategory).toList();
    final categoryName = {for (final c in _categories) c.id: c.name};
    final columns = MediaQuery.sizeOf(context).width >= 600 ? 3 : 2;

    return Scaffold(
      appBar: cuteAppBar('Kasir', emoji: '🛒'),
      body: Column(
        children: [
          SizedBox(
            height: 62,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              children: [
                _CategoryPill(
                  label: 'Semua',
                  emoji: '✨',
                  active: _activeCategory == null,
                  onTap: () => setState(() => _activeCategory = null),
                ),
                for (final c in _categories)
                  _CategoryPill(
                    label: c.name,
                    emoji: categoryEmoji(c.name),
                    active: _activeCategory == c.id,
                    onTap: () => setState(() => _activeCategory = c.id),
                  ),
              ],
            ),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: MessageBanner(message: _error)),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: refresh,
                    child: visible.isEmpty
                        ? ListView(children: const [
                            EmptyState(
                              emoji: '🍃',
                              title: 'Belum ada menu di sini',
                              subtitle: 'Coba pilih kategori lain atau tarik ke bawah untuk memuat ulang.',
                            ),
                          ])
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              mainAxisExtent: 188,
                            ),
                            itemCount: visible.length,
                            itemBuilder: (_, i) {
                              final item = visible[i];
                              return _MenuCard(
                                item: item,
                                emoji: menuEmoji(item.name, category: categoryName[item.categoryId]),
                                qty: cart.qtyOf(item.id),
                                onTap: () => cart.add(item),
                              );
                            },
                          ),
                  ),
          ),
          _CartBar(
            count: cart.count,
            total: cart.total,
            onPay: cart.isEmpty
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CheckoutScreen())),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label, required this.emoji, required this.active, required this.onTap});

  final String label;
  final String emoji;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: active ? AppGradients.header : null,
              color: active ? null : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: active ? Colors.transparent : AppColors.border),
              boxShadow: active ? AppShadows.soft : null,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(emoji, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(fontWeight: FontWeight.w800, color: active ? Colors.white : AppColors.navy)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.item, required this.emoji, required this.qty, required this.onTap});

  final MenuItem item;
  final String emoji;
  final int qty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = qty > 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: selected ? AppColors.primary : AppColors.hairline, width: selected ? 2 : 1),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 72,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(gradient: AppGradients.pastel, borderRadius: BorderRadius.circular(16)),
                      child: Text(emoji, style: const TextStyle(fontSize: 38)),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Text(item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.2)),
                    ),
                    Row(children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(formatRupiah(item.price),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primary)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(gradient: AppGradients.bright, shape: BoxShape.circle),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                      ),
                    ]),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text('×$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bar keranjang mengambang di bawah grid menu.
class _CartBar extends StatelessWidget {
  const _CartBar({required this.count, required this.total, required this.onPay});

  final int count;
  final double total;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final empty = count == 0;
    final fg = empty ? AppColors.navy : Colors.white;
    return SafeArea(
      top: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        decoration: BoxDecoration(
          gradient: empty ? null : AppGradients.header,
          color: empty ? Colors.white : null,
          borderRadius: BorderRadius.circular(26),
          border: empty ? Border.all(color: AppColors.border) : null,
          boxShadow: empty ? AppShadows.soft : AppShadows.lifted,
        ),
        child: Row(
          children: [
            Stack(clipBehavior: Clip.none, children: [
              EmojiBubble('🛍️', size: 44, color: empty ? AppColors.skySoft : Colors.white.withValues(alpha: 0.18)),
              if (!empty)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: AppColors.sky, borderRadius: BorderRadius.circular(999)),
                    child: Text('$count',
                        style: const TextStyle(color: AppColors.navyDeep, fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(empty ? 'Keranjang masih kosong' : '$count item di keranjang',
                      style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12, fontWeight: FontWeight.w700)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(formatRupiah(total), style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: fg)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.navy,
                minimumSize: const Size(64, 46),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              onPressed: onPay,
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Bayar'),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
