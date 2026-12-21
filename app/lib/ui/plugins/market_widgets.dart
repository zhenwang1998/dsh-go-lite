// What the plugin detail sheet adds to a market entry: its tags.

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'plugin_widgets.dart';

/// A quiet titled group of badges in the detail sheet (tags).
class MarketMetaChips extends StatelessWidget {
  const MarketMetaChips({
    super.key,
    required this.title,
    required this.labels,
    this.tone = PluginBadgeTone.neutral,
  });

  final String title;
  final List<String> labels;
  final PluginBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.labelMedium?.copyWith(color: colors.textTertiary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final label in labels) PluginBadge(label, tone: tone)],
        ),
      ],
    );
  }
}
