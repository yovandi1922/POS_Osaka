// apps/mobile/lib/screens/expense_screen.dart
// Form pilih kategori, jumlah, keterangan → insert expenses (kasir boleh insert, tidak boleh baca).
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _Submitted {
  const _Submitted(this.category, this.amount, this.description, this.at);
  final String category;
  final double amount;
  final String description;
  final DateTime at;
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  String _category = 'Operasional';
  final _amount = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;
  String? _error;
  String? _success;
  final List<_Submitted> _submitted = [];

  @override
  void initState() {
    super.initState();
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = parseMoney(_amount.text);
    if (value == null || value <= 0) {
      setState(() => _error = 'Jumlah harus lebih dari 0.');
      return;
    }
    final userId = context.read<AuthController>().userId;
    if (userId == null) {
      setState(() => _error = 'Sesi berakhir, silakan login ulang.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });
    try {
      await context.read<CoffeeRepository>().addExpense(
            userId: userId,
            category: _category,
            amount: value,
            description: _description.text,
          );
      if (!mounted) return;
      setState(() {
        _submitted.insert(0, _Submitted(_category, value, _description.text.trim(), DateTime.now()));
        if (_submitted.length > 10) _submitted.removeLast();
        _success = 'Pengeluaran ${formatRupiah(value)} ($_category) tersimpan.';
        _amount.clear();
        _description.clear();
      });
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = parseMoney(_amount.text);
    return Scaffold(
      appBar: cuteAppBar('Pengeluaran', emoji: '💸'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          MessageBanner(message: _error),
          MessageBanner(message: _success, isError: false),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Kategori', emoji: '🏷️'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in expenseCategories)
                      ChoiceChip(
                        avatar: Text(expenseCategoryEmoji(c)),
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                        labelStyle: TextStyle(
                          fontFamily: kFont,
                          color: _category == c ? Colors.white : AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.navy),
                  decoration: const InputDecoration(labelText: 'Jumlah', prefixText: 'Rp '),
                ),
                if (preview != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 6),
                    child: Text('= ${formatRupiah(preview)}',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                  ),
                const SizedBox(height: 14),
                TextField(
                  controller: _description,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(labelText: 'Keterangan', hintText: 'Contoh: beli es batu & gas'),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Simpan pengeluaran'),
                ),
              ],
            ),
          ),
          if (_submitted.isNotEmpty) ...[
            const SizedBox(height: 16),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Dicatat di sesi ini', emoji: '📝'),
                  const SizedBox(height: 6),
                  for (final s in _submitted)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        EmojiBubble(expenseCategoryEmoji(s.category), size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s.category, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                            if (s.description.isNotEmpty)
                              Text(s.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                          ]),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(formatRupiah(s.amount), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.navy)),
                          Text(formatTime(s.at), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ]),
                      ]),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
