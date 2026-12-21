part of '../plugins_state.dart';

// ── Community market sources ─────────────────────────────────────────────────

/// Built-in third-party discovery sources shown under 「社区目录」.
enum CommunityMarketSourceId { dshMarketPro, dshfind }

/// One community discovery source and its ordered fallback mirrors.
class CommunityMarketSource {
  const CommunityMarketSource({
    required this.id,
    required this.storageKey,
    required this.urls,
  });

  final CommunityMarketSourceId id;

  /// Stable id persisted in SharedPreferences and used for cache filenames.
  final String storageKey;

  /// Primary index URL followed by mirrors tried in order on failure.
  final List<Uri> urls;

  Uri get canonicalUrl => urls.first;

  CommunityMarketSource get alternate => id == CommunityMarketSourceId.dshMarketPro ? dshfind : dshMarketPro;

  static final dshMarketPro = CommunityMarketSource(
    id: CommunityMarketSourceId.dshMarketPro,
    storageKey: 'dsh-market-pro',
    urls: [
      Uri.parse(dshMarketProIndexUrl),
      Uri.parse('https://fastly.jsdelivr.net/gh/bruc3van/awesome-dsh-plugin-pro@main/data/dsh-market-index.json'),
      Uri.parse('https://cdn.jsdelivr.net/gh/bruc3van/awesome-dsh-plugin-pro@main/data/dsh-market-index.json'),
      Uri.parse('https://bruc3van.com/dsh-plugins/index.json'),
    ],
  );

  static final dshfind = CommunityMarketSource(
    id: CommunityMarketSourceId.dshfind,
    storageKey: 'dshfind',
    urls: [Uri.parse(dshfindIndexUrl)],
  );

  static final List<CommunityMarketSource> presets = [dshMarketPro, dshfind];

  static CommunityMarketSource byId(CommunityMarketSourceId id) => switch (id) {
    CommunityMarketSourceId.dshMarketPro => dshMarketPro,
    CommunityMarketSourceId.dshfind => dshfind,
  };

  static CommunityMarketSource? fromStorageKey(String? key) => switch (key) {
    'dsh-market-pro' => dshMarketPro,
    'dshfind' => dshfind,
    _ => null,
  };
}

/// SharedPreferences key storing the user's chosen community discovery source.
const communityMarketSourceKey = 'market.community.source';

class CommunityMarketSourceController extends Notifier<CommunityMarketSource> {
  bool _selectedByUser = false;

  @override
  CommunityMarketSource build() {
    _selectedByUser = false;
    unawaited(_load());
    return CommunityMarketSource.dshMarketPro;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = CommunityMarketSource.fromStorageKey(prefs.getString(communityMarketSourceKey));
      if (saved != null && ref.mounted && !_selectedByUser && state.id != saved.id) {
        state = saved;
      }
    } catch (_) {
      // No preferences backend: stay on the default source for this run.
    }
  }

  Future<void> select(CommunityMarketSource source) async {
    _selectedByUser = true;
    if (state.id != source.id) state = source;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(communityMarketSourceKey, source.storageKey);
    } catch (_) {
      // In-memory selection still takes effect when preferences aren't writable.
    }
  }
}

final communityMarketSourceProvider = NotifierProvider<CommunityMarketSourceController, CommunityMarketSource>(
  CommunityMarketSourceController.new,
);

// ── Market index & file fetch ────────────────────────────────────────────────

typedef MarketIndexFetcher = Future<MarketIndex> Function(Uri url);

/// Thrown when the index could not be downloaded.
class MarketFetchException implements Exception {
  const MarketFetchException(this.message, {this.statusCode});
  final String message;

  /// The HTTP status when the server answered with something other than 200.
  final int? statusCode;

  @override
  String toString() => message;
}

/// GETs [url] and reads it in a background isolate (4–6 MiB for community indexes).
Future<MarketIndex> fetchMarketIndex(Uri url) async {
  final body = (await fetchMarketFile(url)).text!;
  return Isolate.run(() => parseMarketIndexText(body, url));
}

/// One market file and its ETag; [text] is null when the server answered
/// 304 to the [etag] sent (the copy that has it is current).
typedef MarketFile = ({String? text, String? etag});

typedef MarketFileFetcher = Future<MarketFile> Function(Uri url, {String? etag});

/// GETs [url], with `If-None-Match: [etag]` when given.
Future<MarketFile> fetchMarketFile(Uri url, {String? etag}) async {
  final http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..userAgent = 'dsh-app';
  try {
    final request = await http.getUrl(url);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (etag != null) request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
    final response = await request.close().timeout(const Duration(seconds: 30));
    if (etag != null && response.statusCode == HttpStatus.notModified) {
      await response.drain<void>();
      return (text: null, etag: etag);
    }
    if (response.statusCode != HttpStatus.ok) {
      // The error page is unused; finally closes this request's client.
      throw MarketFetchException(appL10n.stateMarketHttpError(response.statusCode), statusCode: response.statusCode);
    }
    final text = await response
        .transform(utf8.decoder)
        .fold(StringBuffer(), (buffer, chunk) {
          if (buffer.length + chunk.length > 32 * 1024 * 1024) {
            throw MarketFetchException(appL10n.stateMarketTooLarge);
          }
          return buffer..write(chunk);
        })
        .timeout(const Duration(seconds: 60));
    return (text: text.toString(), etag: response.headers.value(HttpHeaders.etagHeader));
  } on SocketException {
    throw MarketFetchException(appL10n.stateMarketUnreachable);
  } on TimeoutException {
    throw MarketFetchException(appL10n.stateMarketTimeout);
  } on HttpException {
    throw MarketFetchException(appL10n.stateMarketInterrupted);
  } on TlsException {
    // The handshake or the certificate (HandshakeException, CertificateException):
    // a captive portal, a proxy or a wrong clock, never the catalog's format.
    throw MarketFetchException(appL10n.stateMarketInsecure);
  } on IOException {
    throw MarketFetchException(appL10n.stateMarketUnreachable);
  } on OSError {
    throw MarketFetchException(appL10n.stateMarketUnreachable);
  } finally {
    http.close(force: true);
  }
}

final marketIndexFetcherProvider = Provider<MarketIndexFetcher>((ref) => fetchMarketIndex);

final marketFileFetcherProvider = Provider<MarketFileFetcher>((ref) => fetchMarketFile);

// ── Community market file cache ──────────────────────────────────────────────

/// How long a community index copy on disk is used without asking the server.
const communityMarketFresh = Duration(hours: 6);

/// One cached community index on disk with its validator and mirror URL.
typedef CommunityMarketCopy = ({String text, String? etag, String? mirrorUrl, DateTime at});

/// Persists multi-megabyte community indexes outside SharedPreferences so cold
/// launch isn't slowed down by reading 4–6 MiB JSON blobs into preferences.
abstract interface class CommunityMarketCache {
  Future<CommunityMarketCopy?> read(CommunityMarketSourceId id);
  Future<void> write(CommunityMarketSourceId id, CommunityMarketCopy copy);
}

/// File-backed [CommunityMarketCache] under `<appSupport>/market/`.
/// Gracefully degrades to a no-op when path_provider isn't available (tests).
class FileCommunityMarketCache implements CommunityMarketCache {
  FileCommunityMarketCache({this.rootDir});

  final Future<Directory> Function()? rootDir;
  final Map<CommunityMarketSourceId, Future<void>> _writeQueues = {};
  int _writeSeq = 0;

  Future<Directory> _dir() async {
    final override = rootDir;
    if (override != null) return override();
    final support = await getApplicationSupportDirectory();
    return Directory('${support.path}/market');
  }

  File _bodyFile(Directory dir, CommunityMarketSourceId id) =>
      File('${dir.path}/${CommunityMarketSource.byId(id).storageKey}.index.json');

  File _metaFile(Directory dir, CommunityMarketSourceId id) =>
      File('${dir.path}/${CommunityMarketSource.byId(id).storageKey}.meta.json');

  @override
  Future<CommunityMarketCopy?> read(CommunityMarketSourceId id) async {
    try {
      final dir = await _dir();
      final metaFile = _metaFile(dir, id);
      final bodyFile = _bodyFile(dir, id);
      if (!await metaFile.exists() || !await bodyFile.exists()) return null;
      final meta = jsonDecode(await metaFile.readAsString()) as Map<String, Object?>;
      final at = DateTime.parse(meta['at']! as String);
      final text = await bodyFile.readAsString();
      return (text: text, etag: meta['etag'] as String?, mirrorUrl: meta['mirrorUrl'] as String?, at: at);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(CommunityMarketSourceId id, CommunityMarketCopy copy) {
    final previous = _writeQueues[id] ?? Future<void>.value();
    final current = previous.then((_) => _writeSerialized(id, copy));
    _writeQueues[id] = current;
    current.whenComplete(() {
      if (identical(_writeQueues[id], current)) _writeQueues.remove(id);
    });
    return current;
  }

  Future<void> _writeSerialized(CommunityMarketSourceId id, CommunityMarketCopy copy) async {
    File? bodyTmp;
    File? metaTmp;
    try {
      final dir = await _dir();
      await dir.create(recursive: true);
      final seq = ++_writeSeq;
      final bodyTarget = _bodyFile(dir, id);
      bodyTmp = File('${bodyTarget.path}.tmp.$seq');
      await bodyTmp.writeAsString(copy.text);
      await bodyTmp.rename(bodyTarget.path);
      bodyTmp = null;

      final metaTarget = _metaFile(dir, id);
      metaTmp = File('${metaTarget.path}.tmp.$seq');
      await metaTmp.writeAsString(
        jsonEncode({'etag': copy.etag, 'mirrorUrl': copy.mirrorUrl, 'at': copy.at.toUtc().toIso8601String()}),
      );
      await metaTmp.rename(metaTarget.path);
      metaTmp = null;
    } catch (_) {
      // Missing plugin or disk failure: clean up temp files and let the next
      // session ask the network again.
      for (final tmp in [?bodyTmp, ?metaTmp]) {
        try {
          if (await tmp.exists()) await tmp.delete();
        } catch (_) {}
      }
    }
  }
}

final communityMarketCacheProvider = Provider<CommunityMarketCache>((ref) => FileCommunityMarketCache());

/// Reads [source]: uses the disk copy while younger than [communityMarketFresh]
/// (unless [refresh]); else tries each mirror in [source.urls] in order with
/// `If-None-Match` when talking to the mirror that produced the cached ETag
/// (304 renews the copy); if every mirror fails, falls back to the disk copy
/// at any age.
Future<MarketCatalog> fetchCommunityMarket(
  CommunityMarketSource source, {
  MarketFileFetcher get = fetchMarketFile,
  CommunityMarketCache? cache,
  bool refresh = false,
  DateTime Function()? now,
}) async {
  final clock = now ?? DateTime.now;
  var cached = await cache?.read(source.id);

  Future<MarketCatalog> parse(String text, Uri url) async =>
      MarketCatalog(await Isolate.run(() => parseMarketIndexText(text, url)));

  Uri originFor(CommunityMarketCopy c) =>
      c.mirrorUrl == null ? source.canonicalUrl : (Uri.tryParse(c.mirrorUrl!) ?? source.canonicalUrl);

  if (cached != null && !refresh && clock().difference(cached.at) < communityMarketFresh) {
    try {
      return await parse(cached.text, originFor(cached));
    } on MarketIndexException {
      // Corrupt cached body: drop it so we don't send its ETag and receive 304.
      cached = null;
    }
  }

  Object? failure;
  for (final url in source.urls) {
    try {
      final tag = cached != null && (cached.mirrorUrl == null || cached.mirrorUrl == url.toString())
          ? cached.etag
          : null;
      var file = await get(url, etag: tag);
      String text;
      MarketCatalog catalog;
      if (file.text == null) {
        try {
          text = cached!.text;
          catalog = await parse(text, url);
        } on MarketIndexException {
          // 304 pointed at a corrupt local body: refetch unconditionally once.
          cached = null;
          file = await get(url);
          final freshText = file.text;
          if (freshText == null) {
            throw MarketFetchException(appL10n.stateMarketUnreachable);
          }
          text = freshText;
          catalog = await parse(text, url);
        }
      } else {
        text = file.text!;
        catalog = await parse(text, url);
      }
      await cache?.write(source.id, (text: text, etag: file.etag, mirrorUrl: url.toString(), at: clock()));
      return catalog;
    } on Object catch (error) {
      failure = error;
    }
  }
  if (cached != null) {
    try {
      return await parse(cached.text, originFor(cached));
    } on MarketIndexException {
      // Fall through to network failure.
    }
  }
  throw failure!;
}

typedef CommunityMarketFetcher = Future<MarketCatalog> Function(CommunityMarketSource source, {bool refresh});

/// First read of a source may use the disk copy; re-reading the same source
/// (pull to refresh or 重试 invalidating [marketCatalogProvider]) forces ETag
/// revalidation. Switching between sources stays cache-friendly.
final communityMarketFetcherProvider = Provider<CommunityMarketFetcher>((ref) {
  final indexFetcher = ref.watch(marketIndexFetcherProvider);
  final fileFetcher = ref.watch(marketFileFetcherProvider);
  final cache = ref.watch(communityMarketCacheProvider);
  CommunityMarketSourceId? lastSource;
  return (source, {bool refresh = false}) async {
    final force = refresh || lastSource == source.id;
    lastSource = source.id;
    if (!identical(indexFetcher, fetchMarketIndex)) {
      Object? failure;
      for (final url in source.urls) {
        try {
          return MarketCatalog(await indexFetcher(url));
        } on Object catch (error) {
          failure = error;
        }
      }
      throw failure!;
    }
    return fetchCommunityMarket(source, get: fileFetcher, cache: cache, refresh: force);
  };
});

// ── Labels & entries ─────────────────────────────────────────────────────────

final _starsBucketLabel = RegExp(r'^stars-\d+$');
const _sourceBucketLabels = {'npm', 'git'};

/// Third-party indexes (such as DSH Market Pro) emit star-count buckets
/// (`stars-100`, `stars-1000`) and redundant source-type buckets (`npm`, `git`).
bool isNoisyMarketLabel(String id) => _starsBucketLabel.hasMatch(id) || _sourceBucketLabels.contains(id);

/// One market entry with what the list needs precomputed.
class MarketEntry {
  MarketEntry(
    this.plugin, {
    required this.webOnly,
    required this.categoryTitle,
    this.category,
    this.labels = const [],
  }) : haystack = _haystack(plugin, category, labels),
       featured = plugin.labels.contains('featured');

  final MarketPlugin plugin;

  /// Likely only affects the DSH web UI ([isWebOnlyPlugin]).
  final bool webOnly;
  final bool featured;
  final String? categoryTitle;

  /// Keep the declaration so a cached entry can follow the current UI locale.
  /// [categoryTitle] remains the fallback for callers with only a plain label.
  final MarketDeclaration? category;

  /// Declared labels attached to [plugin], in index order.
  final List<MarketDeclaration> labels;

  /// Non-noise labels for display (strips `stars-*` and `npm`/`git` buckets).
  List<MarketDeclaration> get visibleLabels => [
    for (final label in labels)
      if (!isNoisyMarketLabel(label.id)) label,
  ];

  /// Whether the latest version installs directly from a Git repository.
  bool get isGitSource => plugin.latest.source is MarketGitSource;

  String? categoryTitleIn(String locale) => category?.title.resolve(locale) ?? categoryTitle;

  /// Lowercased name, titles, descriptions, category, labels, keywords and
  /// author.
  final String haystack;

  String get name => plugin.name;

  /// The index's title in [locale].
  String title([String locale = 'zh']) => plugin.displayTitle(locale);

  /// The index's summary in [locale].
  String? summary([String locale = 'zh']) => plugin.displayDescription(locale);

  static String _haystack(MarketPlugin p, MarketDeclaration? category, List<MarketDeclaration> labels) => [
    p.name,
    ...?p.title?.all,
    ...?p.description?.all,
    ...?category?.title.all,
    for (final label in labels) ...[label.id, ...label.title.all],
    ...p.keywords,
    ?p.author,
  ].join('\n').toLowerCase();

  /// Every whitespace-separated term is a substring (works for Chinese
  /// without tokenizing: "小说 写作" matches "小说创作…写作").
  bool matches(List<String> terms) => terms.every(haystack.contains);
}

/// The fetched index plus derived entries.
class MarketCatalog {
  MarketCatalog(this.index)
    : entries = [
        for (final plugin in index.plugins)
          MarketEntry(
            plugin,
            webOnly: isWebOnlyPlugin(plugin, index),
            categoryTitle: index.categories[plugin.category]?.title.resolve('zh'),
            category: index.categories[plugin.category],
            labels: [
              for (final id in plugin.labels) ?index.labels[id],
            ],
          ),
      ];

  final MarketIndex index;
  final List<MarketEntry> entries;

  late final Map<String, MarketEntry> byName = {for (final e in entries) e.name: e};

  /// Declared categories that have at least one entry, in index order.
  late final List<MarketDeclaration> categories = [
    for (final declaration in index.categories.values)
      if (entries.any((e) => e.plugin.category == declaration.id)) declaration,
  ];

  /// Declared labels that have at least one entry, in index order.
  late final List<MarketDeclaration> labels = [
    for (final declaration in index.labels.values)
      if (entries.any((e) => e.plugin.labels.contains(declaration.id))) declaration,
  ];
}

/// Fetched once per app session (backed by disk cache); `ref.invalidate` reloads.
final marketCatalogProvider = FutureProvider<MarketCatalog>((ref) {
  final source = ref.watch(communityMarketSourceProvider);
  return ref.watch(communityMarketFetcherProvider)(source);
}, retry: (_, _) => null);

typedef NpmIntegrityReader = Future<String?> Function(String name, String version);

/// What npm reports as `dist.integrity` for `name@version` (the public
/// registry, then npmmirror); null when neither answers in time.
///
/// The host can't be asked: `pluginManager/inspect` and the install result
/// carry no integrity, and pnpm checks the tarball against whichever
/// registry the host uses without saying what it saw.
final npmIntegrityProvider = Provider<NpmIntegrityReader>((ref) {
  final net = ref.watch(shareNetProvider);
  return (name, version) async =>
      (await net.npmFacts(name, version).timeout(const Duration(seconds: 10), onTimeout: () => null))?.integrity;
});

/// [entry]'s newest version as an install request, replacing the installed
/// copy when [replace] is true.
PluginInstallRequest marketInstallRequest(MarketEntry entry, {bool replace = false}) {
  final plugin = entry.plugin;
  final latest = plugin.latest;
  final target = latest.installTarget(plugin.name);
  return PluginInstallRequest(
    name: plugin.name,
    spec: target.spec,
    registry: target.registry,
    title: entry.title(AppLocale.current.languageCode),
    published: latest.published,
    replaceInstalled: replace,
  );
}

const _webOnlyCategoryIds = {'ui', 'skin', 'skins', 'theme', 'themes', 'client', 'clients', 'web', 'webui', 'web-ui'};
final _webOnlyCategoryTitle = RegExp(r'\b(?:ui|themes?|skins?|panels?|clients?|appearance)\b', caseSensitive: false);
final _webOnlyName = RegExp(r'(?:client-ui|web-ui|webui|(?:^|[-/])(?:themes?|skins?)(?:-|$))');

/// Heuristic for "only changes the DSH web UI or is a separate client".
///
/// Format 1 has no surface field, so this reads what indexes do carry:
/// * the category id: dshfind `ui` (Panels & Views), `skin` (Skins & Themes),
///   `client` (Clients, e.g. dsh-TUI); awesome-dsh-plugin `ui`, `theme`;
/// * otherwise the category's English title (UI / theme / skin / panel /
///   client / appearance), for other indexes (e.g. DSH Market Pro `ui-experience`);
/// * for uncategorized entries, package names like `dsh-client-ui-*`,
///   `*-web-ui`, `*-theme`, `skin-*`.
/// Such plugins load into DSH's web profile but do nothing for this app's
/// native chat; they are hidden by default behind 「显示网页版插件」.
bool isWebOnlyPlugin(MarketPlugin plugin, MarketIndex index) {
  final category = plugin.category;
  if (category != null) {
    if (_webOnlyCategoryIds.contains(category.toLowerCase())) return true;
    final title = index.categories[category]?.title;
    if (title != null && _webOnlyCategoryTitle.hasMatch(title.values['en'] ?? title.resolve('en'))) {
      return true;
    }
  }
  return _webOnlyName.hasMatch(plugin.name);
}

// ── Views, filters & facets ──────────────────────────────────────────────────

/// Search box, category chip, multi-select tags, sort order and web-only switch.
class MarketFilter {
  const MarketFilter({
    this.query = '',
    this.category,
    this.tags = const {},
    this.showWebOnly = false,
    this.sort = MarketSort.defaultOrder,
  });

  final String query;

  /// Category id; null = all.
  final String? category;

  /// Selected tag/label ids; empty = no tag filter.
  final Set<String> tags;

  final bool showWebOnly;

  /// Sort order for the listing.
  final MarketSort sort;

  bool get hasActiveFilters => category != null || tags.isNotEmpty;

  List<String> get terms =>
      query.trim().toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList(growable: false);

  MarketFilter copyWith({
    String? query,
    String? Function()? category,
    Set<String>? tags,
    bool? showWebOnly,
    MarketSort? sort,
  }) => MarketFilter(
    query: query ?? this.query,
    category: category == null ? this.category : category(),
    tags: tags ?? this.tags,
    showWebOnly: showWebOnly ?? this.showWebOnly,
    sort: sort ?? this.sort,
  );
}

/// The community directory's filter state with its search query.
class MarketBrowseState {
  const MarketBrowseState({this.query = '', this.filter = const MarketFilter()});

  final String query;
  final MarketFilter filter;

  MarketFilter get active => filter.copyWith(query: query);

  MarketBrowseState copyWith({String? query, MarketFilter? filter}) =>
      MarketBrowseState(query: query ?? this.query, filter: filter ?? this.filter);
}

class MarketBrowseController extends Notifier<MarketBrowseState> {
  @override
  MarketBrowseState build() {
    ref.listen(communityMarketSourceProvider, (previous, next) {
      if (previous != null && previous.id != next.id) {
        state = state.copyWith(filter: state.filter.copyWith(category: () => null, tags: const {}));
      }
    });
    return const MarketBrowseState();
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  void setCategory(String? category) =>
      state = state.copyWith(filter: state.filter.copyWith(category: () => category));

  void toggleTag(String tag) {
    final next = {...state.filter.tags};
    if (!next.remove(tag)) next.add(tag);
    state = state.copyWith(filter: state.filter.copyWith(tags: Set.unmodifiable(next)));
  }

  void setShowWebOnly(bool show) => state = state.copyWith(filter: state.filter.copyWith(showWebOnly: show));

  void setSort(MarketSort sort) => state = state.copyWith(filter: state.filter.copyWith(sort: sort));

  void resetFilters() =>
      state = state.copyWith(filter: state.filter.copyWith(category: () => null, tags: const {}));
}

final marketBrowseProvider = NotifierProvider<MarketBrowseController, MarketBrowseState>(MarketBrowseController.new);

/// The community directory's effective [MarketFilter] (with the search query).
final marketFilterProvider = Provider<MarketFilter>((ref) => ref.watch(marketBrowseProvider).active);

List<MarketEntry> _sortMarketEntries(
  List<MarketEntry> entries,
  MarketSort sort, {
  MarketStatsSnapshot? stats,
  MarketEngagementState? engagement,
}) => sortByEngagement<MarketEntry>(
  entries,
  sort,
  statsOf: (entry) {
    final base = stats?.pluginStats(entry.name);
    if (engagement == null) return base;
    return engagement.resolve(
      pluginStatsTarget(entry.name),
      base,
      snapshotGeneratedAt: stats?.generatedAt,
    );
  },
  dateOf: (entry) => entry.plugin.latest.published,
);

/// Community entries passing [filter], ordered by [filter.sort]. Pure for testing.
List<MarketEntry> filterMarket(
  MarketCatalog catalog,
  MarketFilter filter, {
  MarketStatsSnapshot? stats,
  MarketEngagementState? engagement,
}) {
  final terms = filter.terms;
  final category = filter.category;
  final tags = filter.tags;
  final matched = [
    for (final entry in catalog.entries)
      if ((filter.showWebOnly || !entry.webOnly || category != null && entry.plugin.category == category) &&
          (category == null || entry.plugin.category == category) &&
          (tags.isEmpty || tags.every(entry.plugin.labels.contains)) &&
          (terms.isEmpty || entry.matches(terms)))
        entry,
  ];
  return _sortMarketEntries(matched, filter.sort, stats: stats, engagement: engagement);
}

/// How many entries the web-only switch hides for the current filter.
int hiddenWebOnlyCount(MarketCatalog catalog, MarketFilter filter) {
  if (filter.showWebOnly) return 0;
  return filterMarket(catalog, filter.copyWith(showWebOnly: true)).length - filterMarket(catalog, filter).length;
}

/// Categories available for [entries] in [catalog]'s declaration order.
List<MarketDeclaration> marketCategoriesFor(
  MarketCatalog catalog,
  Iterable<MarketEntry> entries, {
  String? selected,
  bool includeWebOnly = true,
}) {
  final present = <String>{};
  for (final entry in entries) {
    final id = entry.plugin.category;
    if (id != null && (includeWebOnly || !entry.webOnly)) present.add(id);
  }
  return [
    for (final declaration in catalog.index.categories.values)
      if (present.contains(declaration.id) || declaration.id == selected) declaration,
  ];
}

/// Tag/label chips available for [entries].
///
/// Strips numeric `stars-*` and `npm`/`git` buckets, sorts by hit count, and
/// caps at [limit] while always preserving currently [selected] tags.
List<MarketDeclaration> marketTagsFor(
  MarketCatalog catalog,
  Iterable<MarketEntry> entries, {
  Set<String> selected = const {},
  bool filterNoise = false,
  bool sortByFrequency = false,
  int? limit,
}) {
  final counts = <String, int>{};
  for (final entry in entries) {
    for (final id in entry.plugin.labels) {
      counts[id] = (counts[id] ?? 0) + 1;
    }
  }
  final declarations = catalog.index.labels.values.toList(growable: false);
  final order = <String, int>{for (var i = 0; i < declarations.length; i++) declarations[i].id: i};
  final kept = [
    for (final d in declarations)
      if (((counts[d.id] ?? 0) > 0 && !(filterNoise && isNoisyMarketLabel(d.id))) || selected.contains(d.id)) d,
  ];
  if (sortByFrequency) {
    kept.sort((a, b) {
      final byCount = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
      return byCount != 0 ? byCount : (order[a.id] ?? 0).compareTo(order[b.id] ?? 0);
    });
  }
  if (limit == null || kept.length <= limit) return kept;
  final capped = kept.take(limit).toList();
  final cappedIds = {for (final d in capped) d.id};
  for (final d in kept.skip(limit)) {
    if (selected.contains(d.id) && !cappedIds.contains(d.id)) capped.add(d);
  }
  return capped;
}
