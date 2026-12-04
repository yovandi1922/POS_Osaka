// apps/mobile/lib/screens/stock_screen.dart
// List bahan + input qty cepat + tombol "Masuk" (RPC adjust_stock type 'in').
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/tab_nav.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tab_refresh.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> with TabRefresh<StockScreen> {
  List<Ingredient> _items = [];
  final Map<String, TextEditingController> _inputs = {};
  String _search = '';
  String? _savingId;
  bool _loading = true;
  String? _error;

  @override
  AppTab get tab => AppTab.stok;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void dispose() {
    for (final c in _inputs.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String id) => _inputs.putIfAbsent(id, TextEditingController.new);

  @override
  Future<void> refresh() async {
    try {
      final items = await context.read<CoffeeRepository>().ingredients();
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _stockIn(Ingredient item) async {
    final qty = parseDecimal(_controllerFor(item.id).text);
    if (qty == null || qty <= 0) {
      showSnack(context, 'Isi jumlah stok masuk lebih dari 0.', error: true);
      return;
    }
    setState(() => _savingId = item.id);
    try {
      final updated = await context.read<CoffeeRepository>().adjustStock(item.id, 'in', qty, notes: 'Stok masuk (mobile)');
      if (!mounted) return;
      setState(() {
        _items = [for (final i in _items) i.id == item.id ? updated : i];
        _controllerFor(item.id).clear();
      });
      FocusScope.of(context).unfocus();
      showSnack(context, '${item.name} +${formatNumber(qty, maxFractionDigits: 3)} ${item.unit} tercatat');
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _savingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.trim().toLowerCase();
    // Salinan agar pengurutan tidak mengubah state _items.
    final visible = List.of(q.isEmpty ? _items : _items.where((i) => i.name.toLowerCase().contains(q)))
      // Bahan menipis tampil paling atas.
      ..sort((a, b) {
        final byLow = (a.isLow ? 0 : 1) - (b.isLow ? 0 : 1);
        return byLow != 0 ? byLow : a.name.compareTo(b.name);
      });
    final lowCount = _items.where((i) => i.isLow).length;

    return Scaffold(
      appBar: cuteAppBar('Stok Bahan', emoji: '📦'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari bahan…',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(999)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          if (!_loading && _items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
              child: Row(children: [
                Text('${_items.length} bahan', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                const Text('  ·  ', style: TextStyle(color: AppColors.muted)),
                Text(lowCount > 0 ? '$lowCount perlu restock ⚠️' : 'Semua aman ✅',
                    style: TextStyle(
                      color: lowCount > 0 ? AppColors.warning : AppColors.success,
                      fontWeight: FontWeight.w800,
                    )),
              ]),
            ),
          if (_error != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: MessageBanner(message: _error)),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: refresh,
                    child: visible.isEmpty
                        ? ListView(children: const [EmptyState(emoji: '🔍', title: 'Bahan tidak ditemukan')])
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: visible.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _StockRow(
                              item: visible[i],
                              controller: _controllerFor(visible[i].id),
                              saving: _savingId == visible[i].id,
                              onSubmit: () => _stockIn(visible[i]),
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.item, required this.controller, required this.saving, required this.onSubmit});

  final Ingredient item;
  final TextEditingController controller;
  final bool saving;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final (emoji, tint) = switch (item.status) {
      StockStatus.habis => ('🚨', AppColors.dangerSoft),
      StockStatus.menipis => ('⚠️', AppColors.warningSoft),
      StockStatus.aman => ('📦', AppColors.skySoft),
    };
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              EmojiBubble(emoji, size: 42, color: tint),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.navy)),
                    const SizedBox(height: 2),
                    Text(
                      'Sisa ${formatNumber(item.currentStock, maxFractionDigits: 3)} ${item.unit} · '
                      'min ${formatNumber(item.minStock, maxFractionDigits: 3)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(item.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy),
                  decoration: InputDecoration(
                    hintText: 'Jumlah masuk (${item.unit})',
                    hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted),
                    suffixText: item.unit,
                    isDense: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  textStyle: const TextStyle(fontFamily: kFont, fontSize: 14, fontWeight: FontWeight.w900),
                ),
                onPressed: saving ? null : onSubmit,
                icon: saving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.add_rounded, size: 18),
                label: const Text('Masuk'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
