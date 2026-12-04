// apps/mobile/lib/screens/checkout_screen.dart
// List item + tombol +/−, pilih metode cash/qris/debit, input uang bayar → kembalian otomatis.
// Submit → RPC create_transaction (insert transaksi + item + auto-deduct stok + stock_movements).
// QRIS → QrisScreen (Midtrans); transaksi dicatat server setelah lunas. Tetap ada opsi catat manual (QRIS statis).
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/cart.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'qris_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

/// Saran nominal tunai: uang pas + pembulatan ke pecahan umum.
List<double> quickAmounts(double total) {
  final options = <double>{total};
  for (final step in [10000, 20000, 50000, 100000]) {
    final rounded = (total / step).ceil() * step.toDouble();
    if (rounded > total) options.add(rounded);
  }
  final sorted = options.toList()..sort();
  return sorted.take(4).toList();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _method = PaymentMethod.cash;
  final _paid = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _paid.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  /// QRIS dinamis: transaksi dicatat server setelah Midtrans menyatakan lunas.
  Future<void> _payWithQris(Cart cart) async {
    final navigator = Navigator.of(context);
    final tx = await navigator.push<SaleTransaction>(
      MaterialPageRoute(builder: (_) => QrisScreen(lines: List.of(cart.lines))),
    );
    if (tx == null || !mounted) return;
    cart.clear();
    await _showSuccess(tx);
    navigator.popUntil((route) => route.isFirst);
  }

  Future<void> _showSuccess(SaleTransaction tx) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _SuccessDialog(tx: tx),
      );

  Future<void> _submit(Cart cart) async {
    final total = cart.total;
    final paid = _method == PaymentMethod.cash ? parseMoney(_paid.text) : total;
    if (_method == PaymentMethod.cash && (paid == null || paid < total)) {
      setState(() => _error = 'Uang bayar kurang dari total.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final repo = context.read<CoffeeRepository>();
    final navigator = Navigator.of(context);
    try {
      final tx = await repo.createTransaction(items: cart.lines, method: _method, paidAmount: paid);
      cart.clear();
      if (!mounted) return;
      await _showSuccess(tx);
      navigator.popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final total = cart.total;
    final paid = _method == PaymentMethod.cash ? parseMoney(_paid.text) : total;
    final change = paid == null ? null : paid - total;
    final canSubmit = !cart.isEmpty && (_method != PaymentMethod.cash || (paid != null && paid >= total));

    if (cart.isEmpty && !_submitting) {
      return Scaffold(
        appBar: cuteAppBar('Pembayaran', emoji: '💳'),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const EmptyState(emoji: '🛍️', title: 'Keranjang kosong', subtitle: 'Pilih menu dulu, ya!'),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali ke menu')),
          ]),
        ),
      );
    }

    return Scaffold(
      appBar: cuteAppBar('Pembayaran', emoji: '💳'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          MessageBanner(message: _error),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Pesanan', emoji: '🧾'),
                const SizedBox(height: 8),
                for (final line in cart.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        EmojiBubble(menuEmoji(line.name), size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(line.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.navy)),
                              Text('${formatRupiah(line.price)} × ${line.qty} = ${formatRupiah(line.subtotal)}',
                                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _QtyStepper(
                          qty: line.qty,
                          onMinus: () => cart.decrement(line.menuItemId),
                          onPlus: () => cart.increment(line.menuItemId),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.muted)),
                    ),
                    Text(formatRupiah(total),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.navy)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Metode pembayaran', emoji: '👛'),
                const SizedBox(height: 12),
                Row(children: [
                  for (final (i, m) in PaymentMethod.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _MethodTile(
                        emoji: switch (m) {
                          PaymentMethod.cash => '💵',
                          PaymentMethod.qris => '📱',
                          PaymentMethod.debit => '💳',
                        },
                        label: m.label,
                        selected: _method == m,
                        onTap: () => setState(() => _method = m),
                      ),
                    ),
                  ],
                ]),
                if (_method == PaymentMethod.cash) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _paid,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy),
                    decoration: InputDecoration(
                      labelText: 'Uang diterima',
                      prefixText: 'Rp ',
                      hintText: total.round().toString(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final amount in quickAmounts(total))
                        ActionChip(
                          backgroundColor: AppColors.skySoft,
                          side: BorderSide.none,
                          label: Text(amount == total ? 'Uang pas' : formatRupiah(amount)),
                          onPressed: () => _paid.text = amount.round().toString(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _ChangeBox(change: change),
                ] else if (_method == PaymentMethod.qris) ...[
                  const SizedBox(height: 14),
                  const _InfoNote(
                    emoji: '✨',
                    text: 'QR dibuat otomatis (Midtrans). Transaksi tersimpan sendiri setelah pelanggan membayar.',
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _submitting ? null : () => _submit(cart),
                      child: const Text('Sudah dibayar via QRIS statis? Catat manual'),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 14),
                  _InfoNote(
                    emoji: '👀',
                    text: 'Pastikan pembayaran ${_method.label} sebesar ${formatRupiah(total)} sudah diterima sebelum menyimpan.',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_method == PaymentMethod.qris)
            FilledButton.icon(
              onPressed: canSubmit && !_submitting ? () => _payWithQris(cart) : null,
              icon: const Icon(Icons.qr_code_2_rounded),
              label: Text('Tampilkan QRIS · ${formatRupiah(total)}'),
            )
          else
            FilledButton(
              onPressed: canSubmit && !_submitting ? () => _submit(cart) : null,
              child: _submitting
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text('Simpan transaksi · ${formatRupiah(total)}'),
            ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.qty, required this.onMinus, required this.onPlus});

  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.skySoft, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _RoundButton(icon: Icons.remove_rounded, tooltip: 'Kurangi', onTap: onMinus, background: Colors.white, foreground: AppColors.navy),
        SizedBox(
          width: 30,
          child: Text('$qty',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.navy)),
        ),
        _RoundButton(icon: Icons.add_rounded, tooltip: 'Tambah', onTap: onPlus, background: AppColors.primary, foreground: Colors.white),
      ]),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 32, height: 32, child: Icon(icon, size: 18, color: foreground)),
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({required this.emoji, required this.label, required this.selected, required this.onTap});

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.header : null,
            color: selected ? null : AppColors.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? Colors.transparent : AppColors.border),
            boxShadow: selected ? AppShadows.soft : null,
          ),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontWeight: FontWeight.w900, color: selected ? Colors.white : AppColors.navy)),
          ]),
        ),
      ),
    );
  }
}

class _ChangeBox extends StatelessWidget {
  const _ChangeBox({required this.change});

  final double? change;

  @override
  Widget build(BuildContext context) {
    final c = change;
    final short = c != null && c < 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: c == null ? AppColors.background : (short ? AppColors.dangerSoft : AppColors.successSoft),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Text(short ? '😅' : '🪙', style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        const Expanded(
          child: Text('Kembalian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
        ),
        Text(
          c == null
              ? '—'
              : short
                  ? 'Kurang ${formatRupiah(-c)}'
                  : formatRupiah(c),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: short ? AppColors.danger : AppColors.success,
          ),
        ),
      ]),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.skySoft, borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _SuccessDialog extends StatelessWidget {
  const _SuccessDialog({required this.tx});

  final SaleTransaction tx;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600))),
            Text(value,
                style: TextStyle(
                  fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
                  fontSize: strong ? 18 : 15,
                  color: strong ? AppColors.success : AppColors.navy,
                )),
          ]),
        );

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: EmojiBubble('🎉', size: 84, gradient: AppGradients.pastel)),
            const SizedBox(height: 14),
            const Text('Yeay, transaksi berhasil!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.navy)),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppColors.skySoft, borderRadius: BorderRadius.circular(999)),
                child: Text(tx.invoiceNo,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: AppColors.navy)),
              ),
            ),
            const SizedBox(height: 14),
            row('Total', formatRupiah(tx.total)),
            if (tx.paymentMethod == PaymentMethod.cash) ...[
              row('Bayar', formatRupiah(tx.paidAmount)),
              row('Kembalian', formatRupiah(tx.change), strong: true),
            ] else
              row('Metode', tx.paymentMethod.label),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Transaksi baru')),
          ],
        ),
      ),
    );
  }
}
