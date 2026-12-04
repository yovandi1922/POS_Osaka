// apps/mobile/lib/widgets/common.dart
// Komponen UI kecil yang dipakai berulang — gaya "Sky Café" (biru muda, putih, biru tua; membulat & ramah).
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// App bar bergradien biru tua → biru, sudut bawah membulat, dengan gelembung dekoratif.
PreferredSizeWidget cuteAppBar(String title, {String? emoji, List<Widget>? actions}) {
  return AppBar(
    toolbarHeight: 64,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
    flexibleSpace: const DecoratedBox(
      decoration: BoxDecoration(gradient: AppGradients.header),
      child: Bubbles(),
    ),
    title: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emoji != null) ...[
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
      ],
    ),
    actions: actions,
  );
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
        Positioned(right: -24, top: -30, child: dot(110, 0.08)),
        Positioned(right: 70, bottom: -26, child: dot(56, 0.10)),
        Positioned(right: 140, top: 10, child: dot(14, 0.18)),
        Positioned(left: -20, bottom: -40, child: dot(80, 0.06)),
      ]),
    );
  }
}

/// Emoji di dalam lingkaran/squircle berwarna lembut.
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

/// Kartu putih membulat dengan bayangan kebiruan yang lembut.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = Colors.white});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.soft,
      ),
      child: child,
    );
  }
}

/// Judul bagian kecil: emoji + teks tebal biru tua.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.emoji, this.trailing});

  final String text;
  final String? emoji;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 16)), const SizedBox(width: 6)],
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.navy, letterSpacing: 0.3),
        ),
      ),
      ?trailing,
    ]);
  }
}

/// Kartu angka ringkas (KPI) dengan gelembung emoji.
class KpiTile extends StatelessWidget {
  const KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.emoji,
    this.hint,
    this.tint = AppColors.skySoft,
    this.valueColor = AppColors.navy,
  });

  final String label;
  final String value;
  final String emoji;
  final String? hint;
  final Color tint;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            EmojiBubble(emoji, size: 36, color: tint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: valueColor)),
          ),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

class MessageBanner extends StatelessWidget {
  const MessageBanner({super.key, required this.message, this.isError = true});

  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final fg = isError ? AppColors.danger : AppColors.success;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isError ? AppColors.dangerSoft : AppColors.successSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isError ? '🙈' : '🎉', style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Expanded(child: Text(message!, style: TextStyle(color: fg, fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (status) {
      StockStatus.habis => ('Habis', AppColors.danger, AppColors.dangerSoft),
      StockStatus.menipis => ('Menipis', AppColors.warning, AppColors.warningSoft),
      StockStatus.aman => ('Aman', AppColors.success, AppColors.successSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg)),
      ]),
    );
  }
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
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        EmojiBubble(emoji, size: 76, gradient: AppGradients.pastel),
        const SizedBox(height: 14),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.navy)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        ],
      ]),
    );
  }
}

/// Ambil pesan error yang ramah dari exception.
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
    ));
}
