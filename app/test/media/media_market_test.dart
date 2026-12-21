import 'package:dsh_app/state/media_generation.dart';
import 'package:dsh_app/state/plugins_state.dart';
import 'package:dsh_app/ui/plugins/plugins_screen.dart';
import 'package:dsh_app/ui/settings/media_settings_page.dart';
import 'package:dsh_client/dsh_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/harness.dart';
import '../plugins/support/fake_plugin_host.dart';

void main() {
  test('media names; installed, disabled and absent', () {
    for (final name in ['@dsh-go/media', '@ccchimneyyy/dsh-media', 'dsh-media', '@example/dsh-media']) {
      expect(isMediaPluginName(name), isTrue);
      final installed = PluginBundle.fromJson(bundleJson(name));
      expect(mediaPluginStateOf([installed]), MediaPluginState.ready);
      final disabled = PluginBundle.fromJson(bundleJson(name, enabled: false));
      expect(mediaPluginStateOf([disabled]), MediaPluginState.installable);
    }
    expect(isMediaPluginName('@example/media'), isFalse);
    expect(mediaPluginStateOf([]), MediaPluginState.absent);
    expect(mediaPluginStateOf(null), MediaPluginState.absent);
  });

  late FakePluginCarrier carrier;
  late DshClient client;
  setUp(() {
    carrier = FakePluginCarrier();
    client = DshClient.withCarrier(carrier);
    carrier.handlers['pluginManager/listBundles'] = (_) => sampleBundles;
    carrier.handlers['pluginManager/installBundle'] = (_) => installResult(target: '@dsh-go/media');
  });
  tearDown(() => client.close());

  Future<void> pump(WidgetTester tester, {bool settings = false}) async {
    usePhoneView(tester);
    await tester.pumpWidget(
      testApp(
        settings ? const MediaSettingsPage() : const Scaffold(body: MediaInstallPrompt()),
        overrides: pluginOverrides(fakeHost(client)),
      ),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(MediaInstallPrompt)));
    container.listen(installedPluginsProvider, (_, _) {});
    await tester.pumpAndSettle();
  }

  testWidgets('the generate install prompt opens the plugin market', (tester) async {
    await pump(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(MediaInstallPrompt)));
    expect(container.read(mediaPluginProvider), MediaPluginState.absent);
    await tester.tap(find.text('在此主机上安装'));
    await tester.pumpAndSettle();
    expect(find.byType(PluginsScreen), findsOneWidget);
    expect(carrier.argsOf('pluginManager/installBundle'), isEmpty);
  });

  testWidgets('media settings still offers installation when no plugin serves settings', (tester) async {
    await pump(tester, settings: true);
    expect(find.byType(MediaInstallPrompt), findsOneWidget);
    await tester.tap(find.text('在此主机上安装'));
    await tester.pumpAndSettle();
    expect(find.byType(PluginsScreen), findsOneWidget);
    expect(carrier.argsOf('pluginManager/installBundle'), isEmpty);
  });

  testWidgets('a disabled installed media plugin opens management without reinstalling', (tester) async {
    carrier.handlers['pluginManager/listBundles'] = (_) => [bundleJson('@dsh-go/media', enabled: false)];
    await pump(tester);
    await tester.tap(find.text('在此主机上安装'));
    await tester.pumpAndSettle();
    expect(find.byType(PluginsScreen), findsOneWidget);
    expect(carrier.argsOf('pluginManager/installBundle'), isEmpty);
  });
}
