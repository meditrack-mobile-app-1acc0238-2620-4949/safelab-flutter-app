import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../domain/workspace.dart';
import '../presentation/error_messages.dart';
import '../presentation/status_labels.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .1),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(size * .24),
    ),
    child: Image.asset('assets/images/safelab_shield.png', fit: BoxFit.contain),
  );
}

class SafeLabPanel extends StatelessWidget {
  const SafeLabPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.gradient = false,
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: padding,
        decoration: BoxDecoration(
          color: gradient ? null : panelColor(context),
          gradient: gradient ? safeLabGradient(context) : null,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: .06),
          ),
        ),
        child: child,
      ),
    ),
  );
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.title,
    required this.subtitle,
    this.child,
  });
  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SafeLabPanel(
    gradient: true,
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w800,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 16,
            height: 1.45,
            color: mutedColor(context),
          ),
        ),
        if (child != null) ...[const SizedBox(height: 20), child!],
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(
    this.value, {
    super.key,
    required this.collection,
    required this.t,
  });

  /// Status as the server writes it.
  final String value;
  final RecordCollection collection;
  final Translate t;

  @override
  Widget build(BuildContext context) {
    final tone = statusTone(value, collection);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: statusTint(tone).withValues(alpha: .14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        statusLabel(value, t),
        style: TextStyle(
          color: statusTextColor(context, tone),
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });
  final String title;
  final String value;
  final String subtitle;

  /// Color of the decorative dot.
  final Color color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: SafeLabPanel(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.circle, color: color, size: 11),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  semanticsLabel: title,
                  style: TextStyle(
                    color: mutedColor(context),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: mutedColor(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Metrics side by side, with the height of the tallest one.
class MetricRow extends StatelessWidget {
  const MetricRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [for (final child in children) Expanded(child: child)],
      ),
    ),
  );
}

class RecordCard extends StatelessWidget {
  const RecordCard({
    super.key,
    required this.title,
    this.subtitle = '',
    this.status,
    this.icon = Icons.chevron_right_rounded,
    this.showChevron = true,
    this.actions,
    this.onTap,
  });
  final String title;
  final String subtitle;

  /// Usually a [StatusPill].
  final Widget? status;
  final IconData icon;

  /// Whether a card that can be tapped shows the [icon].
  final bool showChevron;

  /// Menu of changes, shown in place of the [icon].
  final Widget? actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: SafeLabPanel(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 17),
      // The trailing column never takes more than this, so that large text
      // wraps instead of overflowing.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: mutedColor(context),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * .45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (status != null) status!,
                  if (actions != null)
                    actions!
                  else if (onTap != null && showChevron)
                    Icon(icon, color: accentColor(context), size: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DataRowItem extends StatelessWidget {
  const DataRowItem({super.key, required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: mutedColor(context),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => SafeLabPanel(
    child: Row(
      children: [
        Icon(Icons.info_outline_rounded, color: accentColor(context)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(message, style: TextStyle(color: mutedColor(context))),
        ),
      ],
    ),
  );
}

class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(17, 20, 17, 28),
    children: children,
  );
}
