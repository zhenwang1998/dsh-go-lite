// The pieces of the 社区 hub: a picked plugin's row,
// prompt tiles, group rows and the group sheet with its QR code.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../state/community_state.dart';
import '../../state/plugins_state.dart';
import '../common/app_sheet.dart';
import '../common/fluid_bits.dart';
import '../common/list_page_row.dart';
import '../plugins/plugin_detail_sheet.dart' show showMarketPluginSheet;
import '../plugins/plugin_widgets.dart';
import '../settings/settings_widgets.dart' show SettingsTile;
import '../share/qr_code.dart';
import '../theme/app_icons.dart';

/// One hue per hub group (`DshColors.identity`).
abstract final class CommunityHues {
  static const prompts = 0;
  static const groups = 5;
  static const forum = 2;
}

/// Opens [url] outside the app; false when nothing could.
Future<bool> openCommunityLink(BuildContext context, String url) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final uri = Uri.tryParse(url);
  var ok = false;
  try {
    ok = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) messenger?.showSnackBar(SnackBar(content: Text(l10n.botsLinkOpenFailed(uri?.host ?? l10n.botsLink))));
  return ok;
}

/// `10月24日` this year, `2025年10月` before.
String communityDate(DateTime t, {DateTime? now}) {
  final local = t.toLocal();
  return local.year == (now ?? DateTime.now()).year
      ? appL10n.monthDay(local)
      : appL10n.botsYearMonth(local.year, local.month.toString());
}

/// The prompt tiles' icon set (names used in `community.json`).
IconData communityPromptIcon(String? name) => switch (name) {
  'code' => AppIcons.code,
  'doc' => AppIcons.document,
  'bug' => AppIcons.bug,
  'chart' => AppIcons.chart,
  'school' => AppIcons.school,
  'travel' => AppIcons.travel,
  'search' => AppIcons.webSearch,
  'image' => AppIcons.image,
  'write' => AppIcons.write,
  'translate' => AppIcons.translate,
  'terminal' => AppIcons.terminal,
  'mail' => AppIcons.mail,
  'calendar' => AppIcons.calendar,
  _ => AppIcons.featured,
};

IconData communityGroupIcon(String kind) => switch (kind) {
  'qq' => AppIcons.qq,
  'wechat' => AppIcons.wechat,
  'telegram' => AppIcons.telegram,
  'discord' => AppIcons.discord,
  'forum' => AppIcons.forum,
  'github' => AppIcons.code,
  _ => AppIcons.link,
};

/// A recommended plugin, market-row style: icon, name, the curator's line,
/// and the 获取 capsule. Every state opens the market's detail sheet, where
/// installing happens (with its trust note), like the market itself.
class CommunityPluginRow extends ConsumerWidget {
  const CommunityPluginRow({super.key, required this.pick, required this.entry});

  final CommunityPlugin pick;

  /// The plugin in the market index; null while the index loads.
  final MarketEntry? entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = this.entry;
    final plugin = entry?.plugin;
    final locale = Localizations.localeOf(context).languageCode;
    final bundles = ref.watch(installedPluginsProvider.select((s) => s.value));
    final job = plugin == null ? null : ref.watch(pluginInstallsProvider.select((jobs) => jobs[plugin.name]));
    final title = entry?.title(locale) ?? pick.name;
    final subtitle = pick.note ?? entry?.summary(locale) ?? plugin?.author;
    void open() => unawaited(showMarketPluginSheet(context, entry!));
    final trailing = PluginInstallButton(
      status: plugin == null ? MarketInstallStatus.notInstalled : marketInstallStatus(plugin, bundles),
      job: job,
      onPressed: entry == null ? null : open,
    );
    return ListPageRow(
      leading: PluginAvatar(name: pick.name, title: title, icon: plugin?.icon),
      leadingWidth: 40,
      title: title,
      titleStyle: pluginRowTitle(context),
      subtitle: subtitle,
      trailing: trailing,
      onTap: entry == null ? null : open,
    );
  }
}
