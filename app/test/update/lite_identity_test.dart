import 'package:dsh_app/state/app_info.dart';
import 'package:dsh_app/update/update_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shipped update and official links use DSH Go Lite', () {
    expect(updateRepo, 'zhenwang1998/dsh-go-lite');
    expect(AppInfo.officialRepo, 'zhenwang1998/dsh-go-lite');
    expect(AppInfo.officialRepoHost, 'github.com/zhenwang1998/dsh-go-lite');
    expect(githubLatestApi.toString(), 'https://api.github.com/repos/zhenwang1998/dsh-go-lite/releases/latest');
    expect(githubReleasesPage.toString(), 'https://github.com/zhenwang1998/dsh-go-lite/releases/latest');
    expect(
      githubLatestAsset('dsh-go-1.0.0-arm64.apk').toString(),
      'https://github.com/zhenwang1998/dsh-go-lite/releases/latest/download/dsh-go-1.0.0-arm64.apk',
    );
    expect(
      githubReleaseAsset('v1.0.0', 'dsh-go-1.0.0-arm64.apk').toString(),
      'https://github.com/zhenwang1998/dsh-go-lite/releases/download/v1.0.0/dsh-go-1.0.0-arm64.apk',
    );
  });

  test('the retired upstream feed is not a default source', () {
    expect(updateDownloadOrigin, isEmpty);
    final sources = defaultUpdateSources();
    expect(sources.feed, isNull);
    expect(sources.mirrors.map((m) => m.id), ['github', 'ghfast', 'gh-proxy']);
    for (final endpoint in sources.metadataEndpoints()) {
      expect(endpoint.url.host, isNot('dl.chimneys.ai'));
      expect(endpoint.url.toString(), isNot(contains('ccch1mneyyy/dsh-go')));
    }
  });
}
