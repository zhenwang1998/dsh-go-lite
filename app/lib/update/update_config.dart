/// Where in-app updates come from. Everything network-facing about updates is
/// configured here; the conventions and trade-offs are in `docs/release.md`.
///
/// The stable channel is the Lite repository's GitHub Releases. The retired
/// dl.chimneys.ai feed belonged to the old deployment and is not a default;
/// a future Lite feed can be supplied explicitly with the build defines below.
/// Checks compare the configured feed (if any) and GitHub's manifest. The
/// GitHub API backs up its manifest; public accelerators are a last resort.
///
/// Build-time overrides (no code change needed):
/// - `--dart-define=DSH_UPDATE_CHANNEL=run` locks the build to the public
///   preview track (requires an explicit `DSH_UPDATE_MIRROR`/`DSH_UPDATE_FEED`;
///   with no feed configured the preview track has no update source);
/// - `--dart-define=DSH_UPDATE_MIRROR=https://example.com` moves the copy of
///   the release files (empty string = none);
/// - `--dart-define=DSH_UPDATE_FEED=https://example.com/dsh/update.json`
///   asks another manifest in place of the copy's (empty string = none);
/// - `--dart-define=DSH_UPDATE_MIRRORS=https://a.example/,https://b.example/`
///   replaces the public GitHub accelerator list (empty string = none).
library;

import 'lite_release.g.dart';

/// GitHub repository the releases live in.
const updateRepo = liteReleaseSlug;

/// `releases/latest` of the REST API: tag, notes, assets with sizes and
/// SHA-256 digests. Unauthenticated: 60 requests per hour per IP.
final githubLatestApi = Uri.parse('https://api.github.com/repos/$updateRepo/releases/latest');

/// The latest release's page, for "open in browser".
final githubReleasesPage = Uri.parse('https://github.com/$updateRepo/releases/latest');

/// A file attached to the latest release. github.com redirects to the asset
/// CDN; not rate limited like the API and reachable through download mirrors.
Uri githubLatestAsset(String name) => Uri.parse('https://github.com/$updateRepo/releases/latest/download/$name');

/// A file attached to the release tagged [tag].
Uri githubReleaseAsset(String tag, String name) =>
    Uri.parse('https://github.com/$updateRepo/releases/download/$tag/$name');

/// Optional self-hosted release feed. Empty by default: the legacy
/// dl.chimneys.ai deployment must not be used silently. A verified Lite feed
/// can be supplied at build time with `DSH_UPDATE_MIRROR` or `DSH_UPDATE_FEED`.
const updateDownloadOrigin = liteReleaseDownloadOrigin;

/// Standalone preview track (`DSH Run`, package `...dsh_app.run`): serves its
/// own manifest at `/run/update.json` and files under `/run/<version>/` when
/// an explicit mirror or feed is configured.
const runUpdateChannel = 'run';
const runUpdateFeedPath = '/run/$updateManifestName';

/// A way to reach github.com release files. [prefix] null is GitHub itself;
/// otherwise a "prefix + full URL" accelerator (`https://ghfast.top/https://github.com/…`).
/// With [releases] it is a copy of the release files instead:
/// `…/releases/download/v<version>/<file>` → `<releases><version>/<file>`.
class UpdateMirror {
  const UpdateMirror({required this.id, required this.label, this.prefix, this.releases});

  final String id;

  /// Shown under the download progress ("经由 ghfast.top").
  final String label;
  final String? prefix;

  /// Base URL of a self-hosted copy of tagged release files, ending in `/`.
  final String? releases;

  static const github = UpdateMirror(id: 'github', label: 'GitHub');

  /// The app's own mirror at [origin] (default [updateDownloadOrigin]).
  static UpdateMirror selfHosted([String origin = updateDownloadOrigin]) {
    final base = origin.endsWith('/') ? origin.substring(0, origin.length - 1) : origin;
    return UpdateMirror(id: 'dshgo', label: Uri.tryParse(base)?.host ?? base, releases: '$base/download/');
  }

  /// Rewrites a github.com URL to go through this mirror. URLs on other hosts
  /// (a self-hosted CDN) are not touched: the result is null. A copy of the
  /// release files only has tagged releases' files (not `releases/latest`).
  Uri? rewrite(Uri url) {
    if (url.host != 'github.com') return null;
    if (releases case final base?) {
      final segments = url.pathSegments;
      final repo = updateRepo.split('/');
      final tagged =
          segments.length == 6 &&
          segments[0] == repo[0] &&
          segments[1] == repo[1] &&
          segments[2] == 'releases' &&
          segments[3] == 'download' &&
          segments[4].startsWith('v') &&
          segments[4].length > 1;
      if (!tagged) return null;
      return Uri.parse('$base${Uri.encodeComponent(segments[4].substring(1))}/${Uri.encodeComponent(segments[5])}');
    }
    if (prefix == null) return url;
    return Uri.parse('$prefix$url');
  }
}

/// Public GitHub accelerators, tried in order after our copy and GitHub
/// itself. They come and go (domains change every few months, and some answer
/// 403 to whole networks); everything they serve is checked against the
/// release's SHA-256 and, at install time, against the installed app's
/// signing key.
const publicMirrors = [
  UpdateMirror(id: 'ghfast', label: 'ghfast.top', prefix: 'https://ghfast.top/'),
  UpdateMirror(id: 'gh-proxy', label: 'gh-proxy.com', prefix: 'https://gh-proxy.com/'),
];

const _unset = '\u0000';
const _mirrorDefine = String.fromEnvironment('DSH_UPDATE_MIRROR', defaultValue: updateDownloadOrigin);
const _feedDefine = String.fromEnvironment('DSH_UPDATE_FEED', defaultValue: _unset);
const _mirrorsDefine = String.fromEnvironment('DSH_UPDATE_MIRRORS', defaultValue: _unset);
const _channelDefine = String.fromEnvironment('DSH_UPDATE_CHANNEL');

/// Whether this build is pinned to the standalone `DSH Run` preview track.
bool get isRunUpdateChannel => _channelDefine.trim().toLowerCase() == runUpdateChannel;

/// The configuration the app ships with (see the library comment for overrides).
UpdateSources defaultUpdateSources() => buildUpdateSources(
  mirror: _mirrorDefine,
  feed: _feedDefine == _unset ? null : _feedDefine,
  accelerators: _mirrorsDefine == _unset ? null : _mirrorsDefine,
  updateChannel: _channelDefine,
);

/// [defaultUpdateSources] from the defines' values: [mirror] is the origin of
/// a copy of the release files ('' = none); [feed] another manifest to ask
/// (null = the mirror's, '' = none); [accelerators] a comma list replacing
/// [publicMirrors] (null = keep them); [updateChannel] `'run'` pins updates
/// strictly to `<mirror>/run/update.json` (no GitHub, no mirrors).
UpdateSources buildUpdateSources({
  String mirror = updateDownloadOrigin,
  String? feed,
  String? accelerators,
  String updateChannel = '',
}) {
  final origin = mirror.trim().replaceFirst(RegExp(r'/+$'), '');
  if (updateChannel.trim().toLowerCase() == runUpdateChannel) {
    final runFeedUrl = feed ?? (origin.isEmpty ? '' : '$origin$runUpdateFeedPath');
    return UpdateSources(
      feed: runFeedUrl.isEmpty ? null : Uri.tryParse(runFeedUrl),
      useGithubApi: false,
      mirrors: const [],
    );
  }
  final own = origin.isEmpty ? null : UpdateMirror.selfHosted(origin);
  final public = accelerators == null
      ? publicMirrors
      : [
          for (final (i, prefix) in accelerators.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).indexed)
            UpdateMirror(id: 'custom$i', label: Uri.tryParse(prefix)?.host ?? prefix, prefix: prefix),
        ];
  final feedUrl = feed ?? (origin.isEmpty ? '' : '$origin/$updateManifestName');
  return UpdateSources(
    feed: feedUrl.isEmpty ? null : Uri.tryParse(feedUrl),
    mirrors: [?own, UpdateMirror.github, ...public],
  );
}

/// How a metadata endpoint answers.
enum EndpointKind {
  /// GitHub REST `releases/latest` JSON.
  githubApi,

  /// An `update.json` manifest (release asset or self-hosted feed).
  manifest,
}

/// One place to ask "what is the latest release?".
class UpdateEndpoint {
  const UpdateEndpoint({
    required this.id,
    required this.kind,
    required this.url,
    required this.mirrorId,
  });

  /// Stable id, used to remember a working accelerator for equal versions.
  final String id;
  final EndpointKind kind;
  final Uri url;

  /// Mirror the endpoint goes through; downloads prefer the same one.
  final String? mirrorId;

  bool get isAccelerator => mirrorId != null && mirrorId != UpdateMirror.github.id;

  @override
  String toString() => '$id <$url>';
}

/// The ordered list of update sources.
///
/// Metadata ties prefer our feed, then GitHub, then accelerators. A previously
/// selected accelerator wins ties among accelerators.
/// Downloads use the asset URL and its configured mirrors as before.
class UpdateSources {
  const UpdateSources({this.feed, this.useGithubApi = true, this.mirrors = const [UpdateMirror.github]});

  final Uri? feed;
  final bool useGithubApi;
  final List<UpdateMirror> mirrors;

  List<UpdateEndpoint> metadataEndpoints({String? preferred}) {
    final manifests = [
      if (feed case final feed?) UpdateEndpoint(id: 'feed', kind: EndpointKind.manifest, url: feed, mirrorId: null),
      for (final mirror in mirrors)
        if (mirror.rewrite(githubLatestAsset(updateManifestName)) case final url?)
          UpdateEndpoint(id: 'manifest:${mirror.id}', kind: EndpointKind.manifest, url: url, mirrorId: mirror.id),
    ];
    return [
      ...manifests.where((e) => !e.isAccelerator),
      if (useGithubApi)
        UpdateEndpoint(id: 'api', kind: EndpointKind.githubApi, url: githubLatestApi, mirrorId: UpdateMirror.github.id),
      ..._preferFirst(manifests.where((e) => e.isAccelerator).toList(), (e) => e.id == preferred),
    ];
  }

  /// Where to download [urls] from (the asset's own URL first, then any
  /// fallbacks), expanded through the mirrors with [preferredMirror] first.
  /// Non-GitHub URLs are used as they are.
  List<DownloadUrl> downloadUrls(List<Uri> urls, {String? preferredMirror}) {
    final ordered = _preferFirst(mirrors, (m) => m.id == preferredMirror);
    final seen = <Uri>{};
    final out = <DownloadUrl>[];
    for (final url in urls) {
      if (url.host != 'github.com') {
        if (seen.add(url)) {
          out.add(DownloadUrl(url, mirrorId: null, label: url.host));
        }
        continue;
      }
      for (final mirror in ordered) {
        final rewritten = mirror.rewrite(url);
        if (rewritten != null && seen.add(rewritten)) {
          out.add(DownloadUrl(rewritten, mirrorId: mirror.id, label: mirror.label));
        }
      }
    }
    return out;
  }

  static List<T> _preferFirst<T>(List<T> list, bool Function(T) test) {
    final i = list.indexWhere(test);
    if (i <= 0) return List.of(list);
    return [list[i], ...list.sublist(0, i), ...list.sublist(i + 1)];
  }
}

/// One candidate URL for a file download.
class DownloadUrl {
  const DownloadUrl(this.url, {required this.mirrorId, required this.label});

  final Uri url;
  final String? mirrorId;
  final String label;

  @override
  String toString() => url.toString();
}

/// Release asset names (docs/release.md).
const updateManifestName = 'update.json';
const checksumsName = 'SHA256SUMS';
