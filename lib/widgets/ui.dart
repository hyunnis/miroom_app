import 'package:flutter/material.dart';
import '../theme.dart';

class PurpleButton extends StatelessWidget {
  const PurpleButton({super.key, required this.label, required this.onPressed, this.icon, this.secondary = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 19),
        label: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        style: FilledButton.styleFrom(
          backgroundColor: secondary ? Colors.white : MiColors.lavender,
          foregroundColor: secondary ? MiColors.plum : Colors.white,
          side: secondary ? const BorderSide(color: MiColors.lavender) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: secondary ? 0 : 3,
        ),
      ),
    );
  }
}

class MiCard extends StatelessWidget {
  const MiCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color = Colors.white});
  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: const Color(0xFF6F4288).withOpacity(.09), blurRadius: 19, offset: const Offset(0, 9))],
        ),
        child: child,
      );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(text, style: const TextStyle(color: MiColors.plum, fontSize: 22, fontWeight: FontWeight.w900))),
        if (trailing != null) trailing!,
      ]);
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MiColors.ink)),
      );
}

String koreanDate(DateTime date) => '${date.year}년 ${date.month.toString().padLeft(2, '0')}월 ${date.day.toString().padLeft(2, '0')}일';
String shortDate(DateTime date) => '${date.month}월 ${date.day}일';
