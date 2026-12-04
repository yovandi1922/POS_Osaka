// apps/admin/lib/widgets/common.dart
// Kerangka halaman, KPI card, banner, badge, dan helper kecil — gaya "Sky Café".
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// Emoji di dalam squircle berwarna lembut.
class EmojiBubble extends StatelessWidget {
  const EmojiBubble(this.emoji, {super.key, this.size = 44, this.color = AppColors.skySoft, this.gradient});

  final String emoji;
  final double size;
  final Color color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(size * 0.36),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5, height: 1.1)),
    );
  }
}

/// Gelembung transparan untuk menghias area bergradien.
class Bubbles extends StatelessWidget {
  const Bubbles({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(double size, double alpha) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
        );
    return IgnorePointer(
      child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(right: -30, top: -40, child: dot(140, 0.07)),
        Positioned(right: 90, bottom: -30, child: dot(64, 0.09)),
        Positioned(right: 180, top: 14, child: dot(14, 0.18)),
        Positioned(left: -24, bottom: -50, child: dot(100, 0.06)),
      ]),
    );
  }
}

/// Kerangka halaman: emoji + judul + subjudul + aksi + konten scrollable.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    this.emoji,
    this.subtitle,
    this.actions = const [],
    required this.children,
  });

  final String title;
  final String? emoji;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 24),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          spacing: 12,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (emoji != null) ...[
                EmojiBubble(emoji!, size: 52, gradient: AppGradients.pastel),
                const SizedBox(width: 14),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.navy)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ]),
            if (actions.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ),
        const SizedBox(height: 22),
        ...children,
      ],
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.emoji,
    this.subtitle,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final String? title;
  final String? emoji;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Row(children: [
                if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 18)), const SizedBox(width: 8)],
                Expanded(
                  child: Text(title!, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.navy)),
                ),
                ?trailing,
              ]),
            if (subtitle != null)
              Padding(
                padding: EdgeInsets.only(top: 2, left: emoji != null && title != null ? 26 : 0),
                child: Text(subtitle!, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
              ),
            if (title != null || subtitle != null) const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Kartu angka ringkas. [highlight] = versi bergradien biru tua untuk angka utama.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.emoji,
    this.icon,
    this.tone = AppColors.primary,
    this.toneBg = AppColors.skySoft,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? hint;
  final String? emoji;
  final IconData? icon;
  final Color tone;
  final Color toneBg;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final fg = highlight ? Colors.white : AppColors.navy;
    final sub = highlight ? const Color(0xD9FFFFFF) : AppColors.muted;
    final badge = emoji != null
        ? EmojiBubble(emoji!, size: 48, color: highlight ? Colors.white : toneBg)
        : Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: highlight ? Colors.white : toneBg, borderRadius: BorderRadius.circular(17)),
            child: Icon(icon ?? Icons.insights_rounded, color: tone, size: 22),
          );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: highlight ? null : Colors.white,
        gradient: highlight ? AppGradients.header : null,
        borderRadius: BorderRadius.circular(20),
        border: highlight ? null : Border.all(color: AppColors.hairline),
        boxShadow: highlight ? AppShadows.lifted : AppShadows.soft,
      ),
      child: Stack(children: [
        if (highlight) const Positioned.fill(child: Bubbles()),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: sub)),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: fg)),
                    ),
                    if (hint != null) ...[
                      const SizedBox(height: 4),
                      Text(hint!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: sub)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              badge,
            ],
          ),
        ),
      ]),
    );
  }
}

/// Grid responsif untuk KPI card: 1 / 2 / 4 kolom.
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.children, this.maxColumns = 4});

  final List<Widget> children;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 1000 ? maxColumns : (c.maxWidth >= 560 ? 2 : 1);
      final width = (c.maxWidth - (cols - 1) * 16) / cols;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [for (final w in children) SizedBox(width: width, child: w)],
      );
    });
  }
}

/// Dua kolom di layar lebar, bertumpuk di layar sempit.
class ResponsiveRow extends StatelessWidget {
  const ResponsiveRow({super.key, required this.children, this.flex, this.breakpoint = 1000});

  final List<Widget> children;
  final List<int>? flex;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < breakpoint) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 16), children[i]],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(flex: flex?[i] ?? 1, child: children[i]),
          ],
        ],
      );
    });
  }
}

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, required this.message, this.kind = BannerKind.error});

  final String? message;
  final BannerKind kind;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final (fg, bg, emoji) = switch (kind) {
      BannerKind.error => (AppColors.danger, AppColors.dangerSoft, '🙈'),
      BannerKind.success => (AppColors.success, AppColors.successSoft, '🎉'),
      BannerKind.warning => (AppColors.warning, AppColors.warningSoft, '⚠️'),
      BannerKind.info => (AppColors.navy, AppColors.skySoft, '💡'),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 10),
        Expanded(child: Text(message!, style: TextStyle(color: fg, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

enum BannerKind { error, success, warning, info }

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, required this.fg, required this.bg, this.emoji});

  final String label;
  final Color fg;
  final Color bg;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 12)), const SizedBox(width: 4)],
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg)),
      ]),
    );
  }
}

Widget stockPill(StockStatus s) => switch (s) {
      StockStatus.habis => const Pill('Habis', fg: AppColors.danger, bg: AppColors.dangerSoft),
      StockStatus.menipis => const Pill('Menipis', fg: AppColors.warning, bg: AppColors.warningSoft),
      StockStatus.aman => const Pill('Aman', fg: AppColors.success, bg: AppColors.successSoft),
    };

/// Tabel yang bisa di-scroll horizontal di layar sempit.
class ScrollTable extends StatelessWidget {
  const ScrollTable({super.key, required this.table});

  final Widget table;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(constraints: BoxConstraints(minWidth: c.maxWidth), child: table),
      ),
    );
  }
}

class LoadingBox extends StatelessWidget {
  const LoadingBox({super.key, this.height = 160});

  final double height;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: height, child: const Center(child: CircularProgressIndicator()));
}

/// Tampilan kosong yang ramah: emoji besar + pesan.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.emoji, required this.title, this.subtitle});

  final String emoji;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        EmojiBubble(emoji, size: 72, gradient: AppGradients.pastel),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.navy)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        ],
      ]),
    );
  }
}

String errorText(Object e) => e is CoffeeException ? e.message : e.toString();

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Text(error ? '🙈' : '✨', style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ]),
      backgroundColor: error ? AppColors.danger : AppColors.navy,
      behavior: SnackBarBehavior.floating,
      width: 440,
    ));
}

Future<bool> confirmDialog(BuildContext context, String title, String message, {String confirm = 'Hapus'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Text('🤔', style: TextStyle(fontSize: 36)),
      title: Text(title),
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return ok == true;
}
