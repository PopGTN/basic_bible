import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/library/presentation/translation_rights_sheet.dart';
import 'package:basic_bible/src/features/library/presentation/versions_screen_actions.dart';
import 'package:basic_bible/src/features/library/presentation/versions_screen_widgets.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VersionsScreen extends ConsumerStatefulWidget {
  const VersionsScreen({super.key});

  @override
  ConsumerState<VersionsScreen> createState() => _VersionsScreenState();
}

class _VersionsScreenState extends ConsumerState<VersionsScreen>
    with VersionsScreenActions {
  String? _selectedLanguage;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() {
      _isSearching = true;
      _searchQuery = '';
      _searchController.clear();
      _selectedLanguage = null;
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final translationsAsync = ref.watch(availableTranslationsProvider);
    final currentTranslationId = ref.watch(currentTranslationProvider);
    final downloads = ref.watch(translationDownloadsProvider);

    return Scaffold(
      appBar: _isSearching ? _buildSearchBar(t) : _buildNormalBar(t),
      body: translationsAsync.when(
        data: (translations) =>
            _buildList(context, translations, currentTranslationId, downloads),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(t.unableToLoadTranslations(error.toString())),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // App bar builders
  // ---------------------------------------------------------------------------

  AppBar _buildSearchBar(AppLocalizations t) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _stopSearch,
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: t.searchTranslationsHint,
          border: InputBorder.none,
        ),
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
      ),
      actions: [
        if (_searchQuery.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          ),
      ],
    );
  }

  AppBar _buildNormalBar(AppLocalizations t) {
    return AppBar(
      leading: const AppBackButton(),
      title: Text(t.versionsTitle),
      actions: [
        IconButton(
          onPressed: _startSearch,
          icon: const Icon(Icons.search),
          tooltip: t.searchTranslationsTooltip,
        ),
        PopupMenuButton<_MenuAction>(
          onSelected: (action) {
            switch (action) {
              case _MenuAction.importBibleFile:
                importBibleFile(context);
              case _MenuAction.clearTranslationCache:
                clearTranslationCache(context);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _MenuAction.importBibleFile,
              child: Row(
                children: [
                  const Icon(Icons.upload_file),
                  const SizedBox(width: 8),
                  Text(t.importBibleFileAction),
                ],
              ),
            ),
            PopupMenuItem(
              value: _MenuAction.clearTranslationCache,
              child: Row(
                children: [
                  const Icon(Icons.cleaning_services_outlined),
                  const SizedBox(width: 8),
                  Text(t.clearTranslationCacheAction),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // List builder
  // ---------------------------------------------------------------------------

  Widget _buildList(
    BuildContext context,
    List<BibleTranslation> translations,
    String currentTranslationId,
    Map<String, TranslationDownloadStatus> downloads,
  ) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final languageLabels = _languageLabels(translations, localeCode);
    final sortNames = {
      for (final t in translations)
        t.effectiveLanguageName: _sortKey(t.localizedLanguageName(localeCode)),
    };
    final languages = languageLabels.keys.toList()
      ..sort((a, b) => sortNames[a]!.compareTo(sortNames[b]!));

    var filtered = _selectedLanguage == null
        ? translations
        : translations
              .where((tr) => tr.effectiveLanguageName == _selectedLanguage)
              .toList();

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (tr) =>
                tr.id.toLowerCase().contains(q) ||
                tr.name.toLowerCase().contains(q),
          )
          .toList();
    }

    final downloaded =
        filtered
            .where(
              (tr) =>
                  tr.availability == BibleTranslationAvailability.bundled ||
                  tr.availability == BibleTranslationAvailability.downloaded ||
                  tr.availability == BibleTranslationAvailability.imported,
            )
            .toList()
          ..sort(_translationComparator);

    final available =
        filtered
            .where(
              (tr) =>
                  tr.availability ==
                      BibleTranslationAvailability.downloadable ||
                  tr.availability == BibleTranslationAvailability.session,
            )
            .toList()
          ..sort(_translationComparator);

    return ListView(
      children: [
        if (!_isSearching)
          LanguageFilterRow(
            languages: languages,
            labels: languageLabels,
            selected: _selectedLanguage,
            onSelected: (lang) => setState(() => _selectedLanguage = lang),
          ),
        if (downloaded.isNotEmpty) ...[
          TranslationSectionHeader(
            label: AppLocalizations.of(context)!.downloadedSectionHeader,
          ),
          for (final tr in downloaded)
            TranslationTile(
              translation: tr,
              isSelected: tr.id == currentTranslationId,
              isLoading: downloads.containsKey(tr.id),
              progress: downloads[tr.id]?.fraction,
              onShowInfo: () => showTranslationRightsSheet(context, tr),
              onTap: () => selectTranslation(
                context,
                tr.id,
                persist: tr.sourceType != BibleSourceType.session,
              ),
              onOpenForSession: _canDownload(tr)
                  ? () => openTranslationForSession(context, tr)
                  : null,
              onRemoveDownloaded:
                  tr.sourceType == BibleSourceType.download && tr.isLocal
                  ? () => removeDownloadedTranslation(
                      context,
                      translation: tr,
                      allTranslations: translations,
                    )
                  : null,
              onDeleteImported: tr.sourceType == BibleSourceType.import
                  ? () => deleteImportedTranslation(
                      context,
                      translation: tr,
                      allTranslations: translations,
                    )
                  : null,
            ),
        ],
        if (available.isNotEmpty) ...[
          TranslationSectionHeader(
            label: AppLocalizations.of(context)!.availableSectionHeader,
          ),
          for (final tr in available)
            TranslationTile(
              translation: tr,
              isSelected: tr.id == currentTranslationId,
              isLoading: downloads.containsKey(tr.id),
              progress: downloads[tr.id]?.fraction,
              onShowInfo: () => showTranslationRightsSheet(context, tr),
              onTap: tr.availability == BibleTranslationAvailability.session
                  ? () => selectTranslation(context, tr.id, persist: false)
                  : null,
              onOpenForSession: _canDownload(tr)
                  ? () => openTranslationForSession(context, tr)
                  : null,
              // Session-only reads can be kept by downloading them (#28).
              onDownload: _canDownloadToDevice(tr)
                  ? () => downloadTranslation(context, tr)
                  : null,
              onRemoveDownloaded: null,
              onDeleteImported: null,
            ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Downloadable, and the rights holder permits in-app download.
  static bool _canDownload(BibleTranslation tr) =>
      tr.availability == BibleTranslationAvailability.downloadable &&
      (tr.rights?.allowDownload ?? true);

  /// Like [_canDownload], but also lets a session-only read be kept (#28).
  static bool _canDownloadToDevice(BibleTranslation tr) =>
      (tr.availability == BibleTranslationAvailability.downloadable ||
          tr.availability == BibleTranslationAvailability.session) &&
      (tr.rights?.allowDownload ?? true);

  /// Each language (keyed by its catalog name, which filtering uses) and how
  /// to show it, e.g. `German` → `Deutsch (German)`. A label built from
  /// catalog names beats the bare key, so one imported translation without
  /// names can't hide them.
  Map<String, String> _languageLabels(
    List<BibleTranslation> translations,
    String localeCode,
  ) {
    final labels = <String, String>{};
    for (final t in translations) {
      final key = t.effectiveLanguageName;
      final label = t.languageLabel(localeCode);
      final existing = labels[key];
      if (existing == null || (existing == key && label != key)) {
        labels[key] = label;
      }
    }
    return labels;
  }

  /// Lower-cased with common accents folded, so Spanish "árabe" sorts
  /// under a rather than after z.
  static String _sortKey(String name) {
    const folds = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'ñ': 'n',
    };
    return name.toLowerCase().split('').map((c) => folds[c] ?? c).join();
  }

  int _translationComparator(BibleTranslation a, BibleTranslation b) {
    final lang = a.effectiveLanguageName.compareTo(b.effectiveLanguageName);
    if (lang != 0) return lang;
    final order = a.displayOrder.compareTo(b.displayOrder);
    if (order != 0) return order;
    return a.name.compareTo(b.name);
  }
}

enum _MenuAction { importBibleFile, clearTranslationCache }
