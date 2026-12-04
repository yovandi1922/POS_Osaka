// apps/mobile/lib/screens/report_screen.dart
// Omset hari ini / 7 hari / bulan ini + omset per hari + menu terlaris + daftar transaksi.
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';
import '../state/tab_nav.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tab_refresh.dart';

enum ReportRange { today, week, month }

const _txLimit = 200;
const _medals = ['🥇', '🥈', '🥉'];

class _Report {
  const _Report(this.start, this.end, this.daily, this.topMenus, this.txList);
  final String start;
  final String end;
  final List<RevenueByDay> daily;
  final List<MenuPerformance> topMenus;
  final List<SaleTransaction> txList;

  double get revenue => daily.fold(0, (s, d) => s + d.revenue);
  int get transactions => daily.fold(0, (s, d) => s + d.txCount);
  double get average => transactions == 0 ? 0 : revenue / transactions;
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> with TabRefresh<ReportScreen> {
  ReportRange _range = ReportRange.today;
  _Report? _report;
  bool _loading = true;
  String? _error;

  @override
  AppTab get tab => AppTab.laporan;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Future<void> refresh() async {
    final repo = context.read<CoffeeRepository>();
    final end = jakartaDate();
    final start = switch (_range) {
      ReportRange.today => end,
      ReportRange.week => addDays(end, -6),
      ReportRange.month => startOfMonth(end),
    };
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        repo.revenueByDay(start, end),
        repo.menuPerformance(start, end),
        repo.recentTransactions(from: start, to: end, limit: _txLimit),
      ]);
      if (!mounted) return;
      final menus = (results[1] as List<MenuPerformance>).where((m) => m.qtySold > 0).take(5).toList();
      setState(() {
        _report = _Report(start, end, results[0] as List<RevenueByDay>, menus, results[2] as List<SaleTransaction>);
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthController>().isAdmin;
    final report = _report;
    final maxDaily = report == null || report.daily.isEmpty
        ? 1.0
        : report.daily.map((d) => d.revenue).reduce((a, b) => a > b ? a : b).clamp(1, double.infinity).toDouble();

    return Scaffold(
      appBar: cuteAppBar('Laporan', emoji: '📊'),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            SegmentedButton<ReportRange>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ReportRange.today, label: Text('Hari ini')),
                ButtonSegment(value: ReportRange.week, label: Text('7 hari')),
                ButtonSegment(value: ReportRange.month, label: Text('Bulan ini')),
              ],
              selected: {_range},
              onSelectionChanged: (s) {
                setState(() => _range = s.first);
                refresh();
              },
            ),
            const SizedBox(height: 10),
            if (!isAdmin)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('👤 Menampilkan transaksi yang Anda input sebagai kasir.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
              ),
            MessageBanner(message: _error),
            if (_loading && report == null)
              const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
            else if (report != null) ...[
              _RevenueHero(report: report),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: KpiTile(
                    label: 'Transaksi',
                    value: formatNumber(report.transactions),
                    emoji: '🧾',
                    hint: 'dalam periode ini',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: KpiTile(
                    label: 'Rata-rata',
                    value: formatRupiah(report.average),
                    emoji: '🧮',
                    hint: 'per transaksi',
                  ),
                ),
              ]),
              if (report.daily.length > 1) ...[
                const SizedBox(height: 14),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Omset per hari', emoji: '📈'),
                      const SizedBox(height: 12),
                      for (final d in report.daily)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Row(children: [
                            SizedBox(
                              width: 52,
                              child: Text(shortDate(d.day),
                                  style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w700)),
                            ),
                            Expanded(child: _Bar(fraction: d.revenue / maxDaily)),
                            SizedBox(
                              width: 100,
                              child: Text(formatRupiah(d.revenue),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.navy)),
                            ),
                          ]),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Menu terlaris', emoji: '🏆'),
                    const SizedBox(height: 8),
                    if (report.topMenus.isEmpty)
                      const Text('Belum ada penjualan.', style: TextStyle(color: AppColors.muted))
                    else
                      for (final (i, m) in report.topMenus.indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(children: [
                            SizedBox(
                              width: 32,
                              child: Text(i < _medals.length ? _medals[i] : '${i + 1}.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: i < _medals.length ? 20 : 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.muted,
                                  )),
                            ),
                            const SizedBox(width: 6),
                            Text(menuEmoji(m.name, category: m.category), style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(m.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(color: AppColors.skySoft, borderRadius: BorderRadius.circular(999)),
                              child: Text('${formatNumber(m.qtySold)}×',
                                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)),
                            ),
                          ]),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _TransactionList(report: report, showCashier: isAdmin),
            ],
          ],
        ),
      ),
    );
  }
}

class _RevenueHero extends StatelessWidget {
  const _RevenueHero({required this.report});

  final _Report report;

  @override
  Widget build(BuildContext context) {
    final period =
        report.start == report.end ? longDate(report.start) : '${shortDate(report.start)} – ${shortDate(report.end)}';
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.lifted,
      ),
      child: Stack(children: [
        const Positioned.fill(child: Bubbles()),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Omset · $period', style: const TextStyle(color: Color(0xD9FFFFFF), fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(formatRupiah(report.revenue),
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            const EmojiBubble('💰', size: 54, color: Colors.white),
          ]),
        ),
      ]),
    );
  }
}

/// Batang horizontal bergradien biru → biru muda.
class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12,
      decoration: BoxDecoration(color: AppColors.skySoft, borderRadius: BorderRadius.circular(999)),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: fraction.clamp(0.03, 1.0),
        child: Container(
          decoration: BoxDecoration(gradient: AppGradients.bright, borderRadius: BorderRadius.circular(999)),
        ),
      ),
    );
  }
}

/// Daftar transaksi periode terpilih; ketuk satu baris → detail.
class _TransactionList extends StatelessWidget {
  const _TransactionList({required this.report, required this.showCashier});

  final _Report report;
  final bool showCashier;

  @override
  Widget build(BuildContext context) {
    final txs = report.txList;
    final singleDay = report.start == report.end;
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SectionTitle(
              'Daftar transaksi',
              emoji: '🧾',
              trailing: Text('${formatNumber(txs.length)} transaksi',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w700)),
            ),
          ),
          if (txs.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text('Belum ada transaksi.', style: TextStyle(color: AppColors.muted)),
            )
          else ...[
            for (final (i, tx) in txs.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
              InkWell(
                onTap: () => showTransactionDetail(context, tx, showCashier: showCashier),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(singleDay ? formatTime(tx.createdAt) : formatDateTime(tx.createdAt),
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                          const SizedBox(width: 8),
                          _MethodChip(tx.paymentMethod),
                          if (!tx.isPaid) ...[const SizedBox(width: 6), _StatusChip(tx.status)],
                        ]),
                        const SizedBox(height: 2),
                        Text(
                          '${tx.invoiceNo} · ${formatNumber(tx.itemCount)} item',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ]),
                    ),
                    Text(formatRupiah(tx.total),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: tx.isPaid ? AppColors.navy : AppColors.muted,
                          decoration: tx.isPaid ? null : TextDecoration.lineThrough,
                        )),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.skyLight),
                  ]),
                ),
              ),
            ],
            if (txs.length >= _txLimit)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Menampilkan $_txLimit transaksi terbaru.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
              )
            else
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip(this.method);

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        decoration: BoxDecoration(color: AppColors.skySoft, borderRadius: BorderRadius.circular(999)),
        child: Text(method.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary)),
      );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final String status;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(999)),
        child: Text(status == 'void' ? 'Dibatalkan' : status,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.danger)),
      );
}

/// Bottom sheet rincian satu transaksi (struk).
Future<void> showTransactionDetail(BuildContext context, SaleTransaction tx, {bool showCashier = false}) {
  Widget row(String label, String value, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600))),
          Text(value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
                color: color ?? AppColors.navy,
                fontSize: bold ? 18 : null,
              )),
        ]),
      );

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(children: [
            const EmojiBubble('🧾', size: 44),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tx.invoiceNo,
                    style: const TextStyle(
                        fontFamily: 'monospace', fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navy)),
                Text(formatDateTime(tx.createdAt), style: const TextStyle(color: AppColors.muted)),
              ]),
            ),
            if (!tx.isPaid) _StatusChip(tx.status),
          ]),
          if (showCashier && tx.cashierName != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('👤 Kasir: ${tx.cashierName}', style: const TextStyle(color: AppColors.muted)),
            ),
          const Divider(height: 24),
          if (tx.items.isEmpty)
            const Text('Tidak ada rincian item.', style: TextStyle(color: AppColors.muted))
          else
            for (final item in tx.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(menuEmoji(item.menuName ?? ''), style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.menuName ?? 'Menu dihapus',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                      Text('${formatRupiah(item.price)} × ${item.qty}',
                          style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                      if (item.notes != null && item.notes!.isNotEmpty)
                        Text('Catatan: ${item.notes}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                    ]),
                  ),
                  Text(formatRupiah(item.subtotal), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                ]),
              ),
          const Divider(height: 24),
          row('Subtotal', formatRupiah(tx.subtotal)),
          if (tx.discount > 0) row('Diskon', '− ${formatRupiah(tx.discount)}', color: AppColors.danger),
          row('Total', formatRupiah(tx.total), bold: true, color: AppColors.primary),
          const SizedBox(height: 8),
          row('Metode', tx.paymentMethod.label),
          if (tx.paymentMethod == PaymentMethod.cash) ...[
            row('Dibayar', formatRupiah(tx.paidAmount)),
            row('Kembalian', formatRupiah(tx.change)),
          ],
        ],
      ),
    ),
  );
}
