// 设置 › 能力 › 图像与视频 (docs/design/media-generation.md §5.8): the curated
// page over the media plugin's settings (ui/settings/media/), found under the
// namespace whose schema carries the catalogue (the host may rename the
// instance), else the plugin's own name. The schema form is not drawn here
// any more: services, keys, defaults and the cost guard are curated rows.
// Without the plugin on this host: 「在此主机上安装」 opens the plugin market
// where the media plugin comes from.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../state/engine_settings_state.dart';
import '../../state/media_generation.dart';
import '../../state/plugins_state.dart';
import '../common/app_sheet.dart';
import '../common/empty_view.dart';
import '../plugins/plugins_screen.dart';
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import 'media/media_settings_home.dart';

class MediaSettingsPage extends ConsumerWidget {
  const MediaSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final namespaces = ref.watch(engineSettingsProvider.select((s) => s.value?.namespaces));
    final ns =
        (namespaces == null ? null : mediaNamespacesOf(namespaces).firstOrNull) ??
        mediaSettingsNamespaces.where((n) => namespaces?.containsKey(n) ?? false).firstOrNull;
    final plugin = ref.watch(mediaPluginProvider);
    if (ns != null) return MediaSettingsHomePage(ns: ns);
    // Still reading what the host has: the scaffold's own loading state.
    if (namespaces == null && plugin == MediaPluginState.ready) {
      return MediaSettingsHomePage(ns: mediaSettingsNamespaces.first);
    }
    return AppPage.list(title: l10n.mediaSettingsTitle, children: const [SizedBox(height: 48), MediaInstallPrompt()]);
  }
}

/// 「图像与视频」 · 「这台主机还没有图像与视频插件」 · 「在此主机上安装」, which
/// opens the plugin market. Where installation can't happen from here (a
/// refused host) the prompt says why; with the plugin installed but off, the
/// installed list takes over.
class MediaInstallPrompt extends ConsumerWidget {
  const MediaInstallPrompt({super.key, this.compact = false});

  final bool compact;

  Future<void> _install(BuildContext context, WidgetRef ref) async {
    final listed =
        ref
            .read(installedPluginsProvider)
            .value
            ?.any((b) => isMediaPluginName(b.name) && (b.installed || b.availability == 'profile')) ??
        false;
    await openMediaPluginMarket(context, tab: listed ? PluginsTab.installed : PluginsTab.market);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Installed and off still has the plugin pages to go to; otherwise this engine has no way to get it.
    final refused =
        (ref.watch(pluginHostProvider)?.installRefused ?? false) &&
        !(ref
                .watch(installedPluginsProvider)
                .value
                ?.any((b) => isMediaPluginName(b.name) && (b.installed || b.availability == 'profile')) ??
            false);
    return EmptyView(
      icon: AppIcons.generateMedia,
      compact: compact,
      title: l10n.mediaInstallTitle,
      message: refused ? l10n.marketInstallRefused : l10n.mediaInstallBody,
      action: refused
          ? null
          : OutlinedButton(
              onPressed: () => unawaited(_install(context, ref)),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(0, compact ? 38 : 44),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: Text(l10n.mediaInstallAction),
            ),
    );
  }
}

/// The plugin market, where the media plugin is installed on this host (or
/// [tab]: the installed list, where it is updated).
Future<void> openMediaPluginMarket(BuildContext context, {PluginsTab tab = PluginsTab.market}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PluginsScreen(initialTab: tab)));

/// 生成 where the plugin runs but its catalogue is missing, damaged or of a
/// version this app doesn't know (§4.3): no generation mode, and a word that
/// chat works as usual. The installed plugins (to update it) are one tap away.
Future<void> showMediaUnavailableSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (sheet) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: EmptyView(
        icon: AppIcons.generateMedia,
        compact: true,
        title: context.l10n.mediaUnavailableTitle,
        message: context.l10n.mediaUnavailableBody,
        actionLabel: context.l10n.mediaUnavailableAction,
        onAction: () {
          Navigator.of(sheet).pop();
          openMediaPluginMarket(context, tab: PluginsTab.installed);
        },
      ),
    ),
  ),
);

/// 生成 on a host without the plugin (§2.2, M7): the same prompt as a sheet;
/// its button opens the plugin market.
Future<void> showMediaInstallSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (_) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: MediaInstallPrompt(compact: true),
    ),
  ),
);
