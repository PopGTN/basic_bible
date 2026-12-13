// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get bible => 'Bible';

  @override
  String get about => 'About';

  @override
  String get settings => 'Settings';

  @override
  String get aboutDescription => 'From Gravel Hill Bible is a free Bible reader with notes, highlights, a prayer list, a verse of the day, split view and optional Google Drive sync of your notes and settings. It is built and maintained by From Gravel Hill Enterprises (https://fromgravelhill.ca/) and is based on Basic Bible, the open-source app created by PopGTN.';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get french => 'French';

  @override
  String get german => 'German';

  @override
  String get menu => 'Extras';

  @override
  String get readerFootnotesTooltip => 'View footnotes and references';

  @override
  String get readerNotesTooltip => 'View personal notes';

  @override
  String get savedNoteLabel => 'Saved Note';

  @override
  String get savedNotesLabel => 'Saved Notes';

  @override
  String get openAction => 'Open';

  @override
  String get editAction => 'Edit';

  @override
  String get versionsTitle => 'Versions';

  @override
  String get searchTranslationsTooltip => 'Search translations';

  @override
  String get importBibleFileAction => 'Import Bible File';

  @override
  String get clearTranslationCacheAction => 'Clear translation cache';

  @override
  String get clearTranslationCacheTitle => 'Clear translation cache?';

  @override
  String get clearTranslationCacheDescription => 'This removes downloaded translation files, imported source snapshots, and stale translation registry entries from local app storage. Bundled translations will remain available.';

  @override
  String get clearCacheAction => 'Clear cache';

  @override
  String get clearedTranslationCacheMessage => 'Translation cache cleared.';

  @override
  String couldNotClearTranslationCache(Object error) {
    return 'Could not clear translation cache: $error';
  }

  @override
  String get translationsFileTypeLabel => 'Bible files';

  @override
  String unableToLoadTranslations(Object error) {
    return 'Unable to load translations: $error';
  }

  @override
  String couldNotSwitchTranslation(Object error) {
    return 'Could not switch translation: $error';
  }

  @override
  String importedTranslationMessage(Object name) {
    return 'Imported $name.';
  }

  @override
  String importFailedMessage(Object error) {
    return 'Import failed: $error';
  }

  @override
  String deleteTranslationTitle(Object name) {
    return 'Delete $name?';
  }

  @override
  String get deleteImportedTranslationDescription => 'This removes the imported Bible from the app library and cache. The original file on disk will not be deleted.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String deletedTranslationMessage(Object name) {
    return 'Deleted $name.';
  }

  @override
  String couldNotDeleteTranslation(Object error) {
    return 'Could not delete translation: $error';
  }

  @override
  String removeDownloadedTranslationTitle(Object name) {
    return 'Remove $name download?';
  }

  @override
  String get removeDownloadedTranslationDescription => 'This removes the downloaded Bible from local app storage. It will stay in the library as a downloadable option so you can download it again later.';

  @override
  String get removeAction => 'Remove';

  @override
  String removedLocalDownloadMessage(Object name) {
    return 'Removed local download for $name.';
  }

  @override
  String couldNotRemoveDownload(Object error) {
    return 'Could not remove download: $error';
  }

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String get deleteImportAction => 'Delete import';

  @override
  String get removeDownloadAction => 'Remove download';

  @override
  String get availableOfflineTooltip => 'Available offline';

  @override
  String get downloadTranslationTooltip => 'Download translation';

  @override
  String get audioOptionsTooltip => 'Audio options';

  @override
  String get bundledTranslationSource => 'Bundled';

  @override
  String get downloadedTranslationSource => 'Downloaded';

  @override
  String get downloadableTranslationSource => 'Downloadable';

  @override
  String get importedTranslationSource => 'Imported';

  @override
  String get importBibleTitle => 'Import Bible';

  @override
  String unableToPrepareImport(Object error) {
    return 'Unable to prepare import: $error';
  }

  @override
  String get translationDetailsTitle => 'Translation Details';

  @override
  String get translationDetailsDescription => 'Set the library name, abbreviation, language code, and description before the import is saved.';

  @override
  String get translationNameLabel => 'Name';

  @override
  String get translationNameHint => 'World English Bible';

  @override
  String get translationNameRequired => 'Enter a translation name.';

  @override
  String get translationAbbreviationLabel => 'Abbreviation';

  @override
  String get translationAbbreviationHint => 'WEB';

  @override
  String get translationAbbreviationHelp => 'Used the same way built-in abbreviations like KJV and ASV are used.';

  @override
  String get translationAbbreviationRequired => 'Enter an abbreviation.';

  @override
  String get translationAbbreviationTaken => 'That abbreviation is already in use.';

  @override
  String get translationLanguageCodeLabel => 'Language code';

  @override
  String get translationLanguageCodeHint => 'en';

  @override
  String get translationLanguageCodeHelp => 'Use a short code like en, es, fr, or de.';

  @override
  String get translationLanguageCodeRequired => 'Enter a language code.';

  @override
  String get translationDescriptionLabel => 'Description';

  @override
  String get translationDescriptionHint => 'Imported from my_local_bible.xml or my_translation.sqlite';

  @override
  String get importingAction => 'Importing...';

  @override
  String get importTranslationAction => 'Import Translation';

  @override
  String detectedFormatLabel(Object format) {
    return 'Detected format: $format';
  }

  @override
  String booksFoundLabel(int count) {
    return 'Books found: $count';
  }

  @override
  String get searchTranslationsHint => 'Search translations...';

  @override
  String get downloadedSectionHeader => 'Downloaded';

  @override
  String get availableSectionHeader => 'Available';

  @override
  String get downloadAction => 'Download';

  @override
  String get openForSessionAction => 'Open for session';

  @override
  String openedForSessionMessage(Object name) {
    return '$name opened for this session.';
  }

  @override
  String couldNotOpenTranslation(Object error) {
    return 'Could not open translation: $error';
  }

  @override
  String downloadedTranslationMessage(Object name) {
    return '$name downloaded.';
  }

  @override
  String couldNotDownloadTranslation(Object error) {
    return 'Could not download translation: $error';
  }

  @override
  String get importNotAvailableOnWeb => 'Importing local Bible files is not available in the browser yet.';

  @override
  String get languageFilterLabel => 'Language';

  @override
  String get allLanguagesOption => 'All languages';

  @override
  String get selectLanguageTitle => 'Select language';

  @override
  String get readerFontTitle => 'Font';

  @override
  String get readerFontSystemDefault => 'System Default';

  @override
  String get readerFontSectionDefault => 'Default';

  @override
  String get readerFontSectionBundled => 'Included with the app';

  @override
  String get readerFontSectionImported => 'Your fonts';

  @override
  String get readerFontSectionInstalled => 'Installed on this device';

  @override
  String get readerFontImportAction => 'Import a font file';

  @override
  String get readerFontImportHint => 'Choose a .ttf or .otf file';

  @override
  String get readerFontFileTypeLabel => 'Fonts';

  @override
  String get readerFontRemoveTooltip => 'Remove font';

  @override
  String readerFontRemoveTitle(Object fontName) {
    return 'Remove $fontName?';
  }

  @override
  String get readerFontRemoveDescription => 'The imported font file will be deleted from this device.';

  @override
  String get readerFontSearchHint => 'Search installed fonts';

  @override
  String get readerFontNoInstalled => 'No installed fonts were found.';

  @override
  String readerFontNoMatches(Object query) {
    return 'No fonts match “$query”.';
  }

  @override
  String get readerFontScanUnsupported => 'Installed fonts can’t be listed on this platform';

  @override
  String get readerFontScanUnsupportedHint => 'Import a font file instead.';

  @override
  String readerFontImported(Object fontName) {
    return 'Imported $fontName.';
  }

  @override
  String readerFontLoadFailed(Object fontName) {
    return '$fontName could not be loaded.';
  }

  @override
  String get readerFontUnsupportedType => 'Only .ttf and .otf font files can be imported.';

  @override
  String get readerFontNotAFont => 'That file does not look like a valid font.';

  @override
  String get readerFontUnloadable => 'That font file could not be loaded.';

  @override
  String get readerFontImportFailed => 'Could not import that font.';

  @override
  String readerFontDeleteFailed(Object fontName) {
    return 'Could not remove $fontName.';
  }

  @override
  String get readerFontPreviewSample => 'In the beginning God created the heaven and the earth.';

  @override
  String get readerDecreaseTextSize => 'Decrease text size';

  @override
  String get readerIncreaseTextSize => 'Increase text size';

  @override
  String get readerLineSpacingTitle => 'Line spacing';

  @override
  String get readerLineSpacingCompact => 'Compact';

  @override
  String get readerLineSpacingNormal => 'Normal';

  @override
  String get readerLineSpacingRelaxed => 'Relaxed';

  @override
  String get readerLineSpacingLoose => 'Loose';

  @override
  String get translationAboutAction => 'About this translation';

  @override
  String get translationRightsLicenseLabel => 'License';

  @override
  String get translationRightsNoticeLabel => 'Copyright notice';

  @override
  String get translationRightsPermissionsLabel => 'Permissions';

  @override
  String get translationRightsPublicDomain => 'Public domain';

  @override
  String get translationRightsViewLicense => 'View license';

  @override
  String get translationRightsSourceLabel => 'Official source';

  @override
  String get translationRightsNotesAction => 'Full license notes';

  @override
  String get translationRightsDownloadNotPermitted => 'The rights holder does not permit downloading this translation in the app.';

  @override
  String get translationRightsUnknown => 'No copyright or license information is available for this translation.';

  @override
  String get translationRightsUnknownImported => 'You imported this translation from a file, so the app has no copyright or license information for it. Make sure you have the right to use it.';

  @override
  String get searchBibleHint => 'Search the Bible';

  @override
  String get clearAction => 'Clear';

  @override
  String get searchTypePrompt => 'Type a word or phrase to search.';

  @override
  String searchFailed(Object error) {
    return 'Search failed: $error';
  }

  @override
  String get searchNoResults => 'No verses found.';

  @override
  String searchResultsCapped(int limit) {
    return 'Showing the first $limit verses. Add words to narrow it down.';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get searchScopeAll => 'Whole Bible';

  @override
  String get searchScopeOldTestament => 'Old Testament';

  @override
  String get searchScopeNewTestament => 'New Testament';

  @override
  String get searchScopeCurrentBook => 'This book';

  @override
  String get searchScopeCurrentChapter => 'This chapter';

  @override
  String get splitViewTooltip => 'Split view';

  @override
  String get closeSplitViewTooltip => 'Close split view';

  @override
  String get paneTranslationTooltip => 'Translation for this pane';

  @override
  String couldNotLoadTranslation(Object error) {
    return 'Could not load this translation: $error';
  }

  @override
  String get chapterNotFound => 'Chapter not found';

  @override
  String get noteDateFieldModified => 'Last modified';

  @override
  String get noteDateFieldCreated => 'Created';

  @override
  String get noteDateRangeAny => 'Any time';

  @override
  String get noteDateRangeToday => 'Today';

  @override
  String get noteDateRangePastWeek => 'Past week';

  @override
  String get noteDateRangePastMonth => 'Past month';

  @override
  String get noteDateRangePastYear => 'Past year';

  @override
  String get noteTypeNote => 'Note';

  @override
  String get noteTypeHighlightOnly => 'Highlight only';

  @override
  String get notesDateButton => 'Date';

  @override
  String get notesDateButtonCreated => 'Date: Created';

  @override
  String notesDateCreatedRange(Object range) {
    return 'Created: $range';
  }

  @override
  String get notesDateShowSection => 'Show';

  @override
  String get notesDateSortSection => 'By date (newest first)';

  @override
  String get linkedVersesTitle => 'Linked Verses';

  @override
  String get showLessAction => 'Show less';

  @override
  String showAllCountAction(int count) {
    return 'Show all (+$count)';
  }

  @override
  String get readFrontMatterAction => 'Read';

  @override
  String get boldWordsOfJesusTitle => 'Bold Words of Jesus';

  @override
  String get boldWordsOfJesusSubtitle => 'Show the words of Jesus in bold as well as red. Off by default, like most red-letter Bibles.';

  @override
  String get openSourceLicensesTitle => 'Open-source licenses';

  @override
  String get openSourceLicensesSubtitle => 'Libraries and code used by this app';

  @override
  String get exportTranslationHelp => 'Exports the SQLite file for a translation stored on this device. Download a translation from Translations to export it.';

  @override
  String get noDownloadedTranslationsToExport => 'No downloaded translations to export.';

  @override
  String get downloadNotificationChannelName => 'Bible downloads';

  @override
  String get downloadNotificationChannelDescription => 'Progress of Bible translation downloads';

  @override
  String get downloadNotificationStarting => 'Starting…';

  @override
  String get downloadNotificationInstalling => 'Installing…';

  @override
  String downloadNotificationProgressTitle(Object name) {
    return 'Downloading $name';
  }

  @override
  String downloadNotificationDoneTitle(Object name) {
    return '$name downloaded';
  }

  @override
  String get downloadNotificationDoneBody => 'Ready to read offline.';

  @override
  String get downloadNotificationFailedTitle => 'Download failed';

  @override
  String downloadNotificationFailedBody(Object name) {
    return 'Could not download $name.';
  }

  @override
  String get playAudioTooltip => 'Play audio';

  @override
  String get splitFollowMainTitle => 'Open Split View At The Current Chapter';

  @override
  String get splitFollowMainSubtitle => 'Each time split view opens, start the second pane at the chapter the main reader is on. Off by default: the pane stays where you left it until the app is relaunched.';

  @override
  String get searchTooltip => 'Search';

  @override
  String get readerOptionsTooltip => 'Reader options';

  @override
  String get relatedContentAction => 'Related Content';

  @override
  String get fontsAndSettingsAction => 'Fonts & Settings';

  @override
  String get continuousScrollingTitle => 'Continuous Scrolling';

  @override
  String get documentModeTitle => 'Document Mode';

  @override
  String get showNotesAcrossTranslationsTitle => 'Show Notes On Other Translations';

  @override
  String get allSettingsAction => 'All Settings';

  @override
  String get retryAction => 'Retry';

  @override
  String get addNoteAction => 'Add Note';

  @override
  String get viewAction => 'View';

  @override
  String get crossReferencesTitle => 'Cross-References';

  @override
  String get noCrossReferences => 'No cross-references available for this verse.';

  @override
  String couldNotParseReference(Object label) {
    return 'Could not parse reference: $label';
  }

  @override
  String get currentTranslationLabel => 'Current translation';

  @override
  String get backToDetailsAction => 'Back to Details';

  @override
  String get backToNoteAction => 'Back to Note';

  @override
  String readerErrorMessage(Object error) {
    return 'Error: $error';
  }

  @override
  String failedToLoadBible(Object error) {
    return 'Failed to load Bible: $error';
  }

  @override
  String get shareTextCopied => 'Copied, with a link to these verses.';

  @override
  String get highlightAction => 'Highlight';

  @override
  String get noteAction => 'Note';

  @override
  String get copyAction => 'Copy';

  @override
  String get shareAction => 'Share';

  @override
  String get noteHighlightsEditedFromNote => 'Note highlights are edited from the note itself.';

  @override
  String get previewUnavailable => 'Preview unavailable for this reference.';

  @override
  String get openInBibleAction => 'Open in Bible';

  @override
  String get previousChapterTooltip => 'Previous chapter';

  @override
  String get nextChapterTooltip => 'Next chapter';

  @override
  String get sourceDetailsTitle => 'Source details';

  @override
  String get quoteSpeakerLabel => 'Quote speaker';

  @override
  String get lemmaLabel => 'Lemma';

  @override
  String get morphologyLabel => 'Morphology';

  @override
  String get translationNotAvailable => 'Translation not available.';

  @override
  String get currentTranslationNotAvailable => 'Current translation is not available.';

  @override
  String get saveNoteFailed => 'Failed to save note. Please try again.';

  @override
  String get saveAction => 'Save';

  @override
  String get noteFieldLabel => 'Note';

  @override
  String get noteFieldHint => 'Write your note here.';

  @override
  String get primaryVerseTitle => 'Primary Verse';

  @override
  String get removeVerseTitle => 'Remove verse?';

  @override
  String get addVerseAction => 'Add Verse';

  @override
  String get connectedHighlightTitle => 'Connected Highlight';

  @override
  String get noneOption => 'None';

  @override
  String get connectedHighlightDescription => 'This note will keep a connected verse highlight on its primary verse.';

  @override
  String get labelsFieldLabel => 'Labels';

  @override
  String get labelsFieldHint => 'Add a label';

  @override
  String get onlyStandaloneHighlightsRemovable => 'Only standalone highlights can be removed here. Edit a note to change its highlight.';

  @override
  String noteVerseLimit(int count) {
    return 'Notes can be linked to up to $count verses at once. Please select a smaller range.';
  }

  @override
  String get deleteAnnotationTitle => 'Delete?';

  @override
  String get deleteAnnotationDescription => 'This note or highlight will be permanently removed.';

  @override
  String get noReferenceHistory => 'No reference history yet.';

  @override
  String get recentReferencesTitle => 'Recent References';

  @override
  String get referencesTitle => 'References';

  @override
  String get historyTooltip => 'History';

  @override
  String get searchBooksHint => 'Search books';

  @override
  String get chaptersLabel => 'Chapters';

  @override
  String goToReference(Object reference) {
    return 'Go to $reference';
  }

  @override
  String versesInChapter(Object chapter) {
    return 'Verses in $chapter';
  }

  @override
  String get keepOneTranslationMessage => 'Keep at least one translation on this device. Download or import another one before removing this one.';

  @override
  String get hymnsTab => 'Hymns';

  @override
  String get hymnSearchHint => 'Number, title, words or author';

  @override
  String get hymnSortTooltip => 'Sort';

  @override
  String get hymnSortNumber => 'By number';

  @override
  String get hymnSortAlphabetical => 'Alphabetical';

  @override
  String get hymnFavoritesOnly => 'Show favorites';

  @override
  String get hymnShowAll => 'Show all hymns';

  @override
  String get hymnCountLabel => 'Hymns';

  @override
  String get hymnNoResults => 'No hymns match your search.';

  @override
  String get hymnNoFavorites => 'No favorites yet. Tap the star on a hymn to add it.';

  @override
  String get hymnPickHint => 'Choose a hymn to read it here.';

  @override
  String get hymnalLoadError => 'This hymn book could not be opened.';

  @override
  String get hymnChorusLabel => 'Chorus';

  @override
  String get hymnOptionalChorus => 'Optional chorus';

  @override
  String get hymnOptionalVerse => 'Optional verse';

  @override
  String get hymnAddFavorite => 'Add to favorites';

  @override
  String get hymnRemoveFavorite => 'Remove from favorites';

  @override
  String get hymnCopied => 'Hymn copied';

  @override
  String get hymnPrint => 'Print';

  @override
  String get hymnPrevious => 'Previous hymn';

  @override
  String get hymnNext => 'Next hymn';

  @override
  String get hymnDisplaySettings => 'Display settings';

  @override
  String get hymnTextSize => 'Text size';

  @override
  String get hymnChorusEveryVerse => 'Show chorus after every verse';

  @override
  String get hymnChorusEveryVerseSubtitle => 'When off, the chorus appears once after verse 1, as in the printed book.';

  @override
  String get hymnShowDetails => 'Show author, meter and tune';

  @override
  String get hymnShowOptional => 'Show optional verses and choruses';

  @override
  String get hymnAboutBook => 'About this book';

  @override
  String get hymnReportConcern => 'Report a copyright concern';

  @override
  String get hymnReportUnavailable => 'Could not open the report page. Please try again later.';

  @override
  String get hymnalPublisher => 'Publisher';

  @override
  String get hymnalEdition => 'Edition';

  @override
  String get hymnalIsbn => 'ISBN';

  @override
  String get hymnalCopyright => 'Copyright';

  @override
  String get hymnalPermission => 'Permission';

  @override
  String get hymnalSource => 'Source';

  @override
  String get hymnalSourceBundled => 'Included with the app';

  @override
  String get hymnalSourceImported => 'Imported from a file on this device';

  @override
  String hymnalSourceRepository(String source) {
    return 'Downloaded from $source';
  }

  @override
  String get hymnalSourceBundledShort => 'Included';

  @override
  String get hymnalSourceImportedShort => 'Imported';

  @override
  String get hymnalSourceRepositoryShort => 'Downloaded';

  @override
  String get hymnalThirdPartyNotice => 'This book did not come with the app. Its rights are the responsibility of whoever provided it.';

  @override
  String get hymnalLibraryTitle => 'Hymn books';

  @override
  String get hymnalManageBooks => 'Manage hymn books';

  @override
  String get hymnalInstalledSection => 'On this device';

  @override
  String get hymnalAvailableSection => 'Available from repositories';

  @override
  String get hymnalImportFile => 'Import a hymn book file';

  @override
  String get hymnalImportSubtitle => 'Hymn book JSON files (.json or .json.gz)';

  @override
  String hymnalImported(String title) {
    return 'Added \"$title\"';
  }

  @override
  String hymnalImportFailed(String error) {
    return 'Could not import: $error';
  }

  @override
  String get hymnalOpenBook => 'Open';

  @override
  String hymnalDeleteTitle(String title) {
    return 'Remove \"$title\"?';
  }

  @override
  String get hymnalDeleteMessage => 'The book is removed from this device. Your favorites for it are kept in case you add it again.';

  @override
  String get hymnalNoRepoBooks => 'No hymn books are available from your repositories yet.';

  @override
  String get hymnalDownload => 'Download';

  @override
  String get hymnalDownloaded => 'Installed';

  @override
  String get hymnalNotDownloadable => 'Listed only — not offered for download';

  @override
  String hymnalDownloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get manageRepositories => 'Manage repositories';

  @override
  String get manageRepositoriesSubtitle => 'Where hymn books can be downloaded from';

  @override
  String get repositoriesTitle => 'Repositories';

  @override
  String get repositoriesIntro => 'Repositories list hymn books you can download. The official repository is run by this app\'s developers; any others are run by third parties.';

  @override
  String get repositoryOfficial => 'Official';

  @override
  String get repositoryAdd => 'Add repository';

  @override
  String get repositoryUrlLabel => 'Repository address (https://…)';

  @override
  String get repositoryCheck => 'Check';

  @override
  String repositoryAdded(String name) {
    return 'Added \"$name\"';
  }

  @override
  String repositoryAddFailed(String error) {
    return 'Could not add the repository: $error';
  }

  @override
  String get repositoryRefresh => 'Refresh';

  @override
  String get repositoryRemove => 'Remove';

  @override
  String repositoryRemoveTitle(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String get repositoryRemoveMessage => 'Hymn books downloaded from this repository will also be removed from this device.';

  @override
  String get repositoryLoadFailed => 'Could not load this repository right now.';

  @override
  String repositoryMaintainer(String name) {
    return 'Maintained by $name';
  }

  @override
  String get repositoryOwnerNote => 'From the repository owner:';

  @override
  String get repositoryDisclaimerTitle => 'Third-party repository';

  @override
  String get repositoryDisclaimerBody => 'This repository is run by a third party, not by the developers of this app. We do not host, review or distribute its content, and we cannot confirm that its owner has permission to share it. You are responsible for what you download. To report a copyright problem with a book from this repository, use \"Report a copyright concern\" on that book\'s About page, which contacts the repository owner.';

  @override
  String get repositoryDisclaimerAccept => 'I understand this content is not provided by this app';

  @override
  String get legalTitle => 'Legal & takedown requests';

  @override
  String get legalSubtitle => 'Content rights, third-party sources and how to request removal';

  @override
  String get legalBundledHeading => 'Content included with the app';

  @override
  String get legalBundledBody => 'Hymn books included with the app are distributed with their publishers\' permission. Each book\'s copyright and permission notices are shown on its About page and are added to every hymn you copy, share or print.';

  @override
  String get legalThirdPartyHeading => 'Third-party repositories';

  @override
  String get legalThirdPartyBody => 'Repositories you add yourself are run by other people. Their content is not hosted, reviewed or distributed by the developers of this app, and we make no promise that their owners have the right to share it. Requests about that content should go to the repository owner, whose contact is shown on each book\'s About page.';

  @override
  String get legalImportedHeading => 'Files you import';

  @override
  String get legalImportedBody => 'Imported files stay on your device and are never shared by the app. Only import files you have the right to use.';

  @override
  String get legalTakedownHeading => 'Takedown requests';

  @override
  String get legalTakedownBody => 'If you hold the rights to content included with the app or listed in the official repository and want it removed, send a takedown request. Name the book and hymn numbers, the work you own, and how we can reach you. Once a request is confirmed, the content is withdrawn from the official repository, and withdrawn books are removed from devices the next time the app refreshes its repositories.';

  @override
  String get legalReportButton => 'Send a takedown request';

  @override
  String hymnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hymns',
      one: '1 hymn',
    );
    return '$_temp0';
  }

  @override
  String get repositoryGuide => 'How repositories work, and how to make your own';

  @override
  String get hymnalNameTitle => 'Name this hymn book';

  @override
  String get hymnalNameLabel => 'Name';

  @override
  String get hymnalNameRequired => 'Enter a name';

  @override
  String get hymnalShortNameLabel => 'Short name (optional)';

  @override
  String get hymnalShortNameHelper => 'Shown at the top of the Hymns tab, e.g. BHB';

  @override
  String get hymnalImportAction => 'Import';

  @override
  String hymnalImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count hymns.',
      one: 'Found 1 hymn.',
    );
    return '$_temp0';
  }

  @override
  String get hymnalImportReplaces => 'This book is already on this device. Importing replaces it; your favorites are kept.';

  @override
  String get hymnalRename => 'Rename';

  @override
  String get hymnalRenameAction => 'Save';

  @override
  String get hymnalImportGuide => 'How to import';

  @override
  String get hymnalMakeGuide => 'Make your own hymn book file';

  @override
  String get linkOpenFailed => 'Could not open the link.';

  @override
  String get reportChooseRoute => 'How would you like to send it?';

  @override
  String reportByEmail(String email) {
    return 'Email $email';
  }

  @override
  String get reportByEmailSubtitle => 'Private. Opens your email app.';

  @override
  String get reportByGitHub => 'Open a GitHub issue';

  @override
  String get reportByGitHubSubtitle => 'Public: anyone can read it. Needs a GitHub account.';

  @override
  String reportNoEmailApp(String email) {
    return 'No email app opened. Write to $email.';
  }

  @override
  String get hymnTextSmaller => 'Smaller text';

  @override
  String get hymnTextLarger => 'Larger text';

  @override
  String get hymnOpenOnNumber => 'Open a hymn when you type its number';

  @override
  String get hymnOpenOnNumberSubtitle => 'Typing 122 in the search box opens hymn 122. If longer numbers start the same way (12 → 120–129), it opens after a short pause.';

  @override
  String get settingsAppStartup => 'App Startup';

  @override
  String get settingsOpenBibleTabTitle => 'Open Bible Tab By Default';

  @override
  String get settingsOpenBibleTabSubtitle => 'Start on the Bible page instead of the Home tab when the app opens.';

  @override
  String get settingsBibleViewerSection => 'Bible Viewer';

  @override
  String get settingsShowIntroductionsTitle => 'Show Introductions';

  @override
  String get settingsShowIntroductionsSubtitle => 'Show book introductions and front-matter blocks when they exist.';

  @override
  String get settingsBoldDivineNameTitle => 'Bold Divine Name (LORD)';

  @override
  String get settingsBoldDivineNameSubtitle => 'Display the divine name (LORD / Yahweh) in bold. Off by default — turn on if your translation marks it.';

  @override
  String get settingsUnderlineProperNamesTitle => 'Underline Proper Names';

  @override
  String get settingsUnderlineProperNamesSubtitle => 'Underline proper nouns when the source marks them.';

  @override
  String get settingsHighlightStrongsTitle => 'Highlight Strong\'s Words';

  @override
  String get settingsHighlightStrongsSubtitle => 'Underline and colour words the source links to Strong\'s numbers or other word tags. Off by default.';

  @override
  String get settingsBracketAdditionsTitle => 'Bracket Translator Additions';

  @override
  String get settingsBracketAdditionsSubtitle => 'Show translator-supplied words in [brackets]. Turn this off if you prefer italic-only rendering.';

  @override
  String get settingsSourceBoldTitle => 'Use Source Bold Styling';

  @override
  String get settingsSourceBoldSubtitle => 'Respect bold-style emphasis from the source format for tags such as keywords and explicit bold spans.';

  @override
  String get settingsSourceDetailsTitle => 'Show Source Details';

  @override
  String get settingsSourceDetailsSubtitle => 'Show study metadata such as Strong\'s numbers, lemmas, morphology, and quote speakers in the verse details sheet. Off by default.';

  @override
  String get settingsVerseSelectorTitle => 'Enable Verse Selector';

  @override
  String get settingsVerseSelectorSubtitle => 'Allow the reference picker to drill into verse selection instead of only picking chapters. Off by default.';

  @override
  String get settingsNotesSection => 'Notes';

  @override
  String get settingsConfirmUnlinkTitle => 'Confirm Before Removing Linked Verses';

  @override
  String get settingsConfirmUnlinkSubtitle => 'Show a confirmation dialog before unlinking a verse from a note.';

  @override
  String get showNotesAcrossTranslationsSubtitle => 'Show notes and highlights on a verse even if they were saved while reading a different translation. Off by default.';

  @override
  String get settingsAdvancedTitle => 'Advanced';

  @override
  String get settingsAdvancedSubtitle => 'Developer tools — export translation databases';

  @override
  String get advancedWarning => 'These tools are intended for development and debugging. Exported database files contain parsed Bible content — verify you have the right to redistribute a translation before sharing it.';

  @override
  String get advancedCatalogUrlSaved => 'Translation catalog URL saved.';

  @override
  String get advancedCatalogUrlReset => 'Translation catalog URL reset to default.';

  @override
  String advancedCouldNotSaveCatalog(Object error) {
    return 'Could not save catalog URL: $error';
  }

  @override
  String advancedCouldNotResetCatalog(Object error) {
    return 'Could not reset catalog URL: $error';
  }

  @override
  String get advancedExportHeading => 'Export Translation Databases';

  @override
  String get advancedWebExportNotice => 'Browser builds can read and cache translations, but exporting cached database files is not available on web yet.';

  @override
  String advancedFailedToLoadTranslations(Object error) {
    return 'Failed to load translations: $error';
  }

  @override
  String get advancedCatalogTitle => 'Translation Catalog URL';

  @override
  String get advancedCatalogDescription => 'Override the remote JSON catalog used to load available translations. Leave blank or tap Reset to go back to the built-in default source.';

  @override
  String get advancedCatalogUrlLabel => 'Catalog URL';

  @override
  String get advancedCatalogUsingDefault => 'Using built-in default catalog endpoint.';

  @override
  String get advancedCatalogUsingCustom => 'Using custom catalog endpoint override.';

  @override
  String advancedCatalogDefaultLabel(Object url) {
    return 'Default: $url';
  }

  @override
  String get advancedResetToDefault => 'Reset To Default';

  @override
  String get advancedCatalogUrlInvalid => 'Enter a full URL like https://example.com/catalog.json';

  @override
  String get advancedCatalogUrlNeedsHttps => 'Catalog URLs must use https:// (http:// is only allowed for localhost).';

  @override
  String advancedExportCompleted(Object name) {
    return 'Export completed for $name.';
  }

  @override
  String advancedExportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get exportAction => 'Export';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncUnavailableOnWeb => 'Google sync is not available in the browser';

  @override
  String get syncUnavailableOnWebHint => 'Use the mobile or desktop app to sync notes.';

  @override
  String get syncNotConfigured => 'Google sync is not configured for this build';

  @override
  String get syncNotConfiguredHint => 'OAuth client ids are missing — see docs/google_sync_setup.md.';

  @override
  String get syncSignInTitle => 'Sign in with Google';

  @override
  String get syncSignInSubtitle => 'Back up your notes, highlights, prayer list and settings to your own Google Drive and sync them, along with where you are reading, across your devices.';

  @override
  String get syncModeTitle => 'Sync mode';

  @override
  String get syncModeDescription => 'Automatic syncs after you change notes, your prayer list or settings, when you open the app and when you leave it. Manual sync only runs when you tap Sync now.';

  @override
  String syncContinueReading(Object place) {
    return 'Continue reading $place from your other device?';
  }

  @override
  String get syncContinueReadingAction => 'Open';

  @override
  String get syncModeAutomatic => 'Automatic';

  @override
  String get syncModeManual => 'Manual';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncNotSyncedYet => 'Not synced yet';

  @override
  String syncLastSynced(Object when) {
    return 'Last synced $when';
  }

  @override
  String get syncJustNow => 'just now';

  @override
  String syncMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String syncHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get syncChooseTitle => 'Choose what to sync';

  @override
  String get syncChooseEverything => 'Everything';

  @override
  String syncChooseSome(int count, int total) {
    return '$count of $total items';
  }

  @override
  String get syncChooseNothing => 'Nothing';

  @override
  String get syncEverythingTitle => 'Sync everything';

  @override
  String get syncEverythingSubtitle => 'Also includes anything added to sync in future versions.';

  @override
  String get syncTypeNotes => 'Notes and highlights';

  @override
  String get syncTypeNotesSubtitle => 'Your notes, highlights and the verses they are linked to';

  @override
  String get syncTypePrayerList => 'Prayer list';

  @override
  String get syncTypePrayerListSubtitle => 'Names and requests on your prayer list';

  @override
  String get syncTypeSettings => 'Settings';

  @override
  String get syncTypeSettingsSubtitle => 'Theme, language and how the Bible text is shown';

  @override
  String get syncTypeReadingPosition => 'Reading position';

  @override
  String get syncTypeReadingPositionSubtitle => 'Offers to continue where you stopped reading on another device';

  @override
  String get syncChooseFooter => 'These choices apply to this device only. Turning an item off stops syncing it here; the copy already in your Google Drive is kept, and anything you change while it is off syncs when you turn it back on.';

  @override
  String get syncTypeHymnFavorites => 'Hymn favourites';

  @override
  String get syncTypeHymnFavoritesSubtitle => 'The hymns you starred, in every hymn book';

  @override
  String get syncTypeHymnBooks => 'Hymn books';

  @override
  String get syncTypeHymnBooksSubtitle => 'Which books you have. Books from a repository are offered for download on your other devices';

  @override
  String get syncTypeImportedHymnBooks => 'Imported hymn book files';

  @override
  String get syncTypeImportedHymnBooksSubtitle => 'Also copies books you imported from a file to your Google Drive, so your other devices can download them. Only sync books you have the right to copy.';

  @override
  String get deleteDataTitle => 'Delete your data';

  @override
  String get deleteDataEntrySubtitle => 'Remove notes, lists and other data from this device or your Google Drive';

  @override
  String get deleteDataWhat => 'What to delete';

  @override
  String get deleteDataWhere => 'Where';

  @override
  String get deleteDataHymnBooksHint => 'Downloaded and imported books, and their synced files. Built-in books stay.';

  @override
  String get deleteDataSettingsHint => 'On this device, settings go back to their defaults.';

  @override
  String get deleteDataOnDevice => 'This device';

  @override
  String get deleteDataOnDrive => 'Google Drive';

  @override
  String get deleteDataBoth => 'Both';

  @override
  String get deleteDataOnDeviceHint => 'Your Google Drive copy is kept. Syncing these items stops on this device, or the next sync would bring them back.';

  @override
  String get deleteDataOnDriveHint => 'This device keeps its data. Syncing these items stops on this device, or the next sync would upload them again.';

  @override
  String get deleteDataBothHint => 'Deleted here and from your Google Drive. Other devices that still sync these items will upload their own copy again; delete them there too or turn their sync off.';

  @override
  String get deleteDataSignedOutHint => 'You are not signed in, so only this device\'s data can be deleted.';

  @override
  String get deleteDataAction => 'Delete';

  @override
  String get deleteDataConfirmTitle => 'Delete this data?';

  @override
  String deleteDataConfirmBody(String items, String place) {
    return '$items will be deleted from: $place. This can\'t be undone.';
  }

  @override
  String get deleteDataDone => 'Deleted.';

  @override
  String deleteDataFailed(String error) {
    return 'Could not delete everything: $error';
  }

  @override
  String get hymnalFromOtherDevicesSection => 'From your other devices';

  @override
  String get hymnalImportedOnOtherDevice => 'Imported on another device';

  @override
  String get hymnalRemoveFromList => 'Remove from list';

  @override
  String get syncNowAction => 'Sync now';

  @override
  String get signOutAction => 'Sign out';

  @override
  String get noteStorageTitle => 'Note storage';

  @override
  String get noteStorageCalculating => 'Calculating local note database size…';

  @override
  String noteStorageCounts(int active, int deleted) {
    return '$active active • $deleted deleted tombstones';
  }

  @override
  String get purgeDeletedNotesTitle => 'Delete old deleted notes';

  @override
  String get purgeDeletedNotesSubtitle => 'Removes tombstones older than 30 days so storage stays tidy without deleting active notes.';

  @override
  String get resetNotesTitle => 'Reset all saved notes';

  @override
  String get resetNotesSubtitle => 'Clears every note and highlight from this device.';

  @override
  String get exportNotesTitle => 'Export Notes';

  @override
  String get exportNotesSubtitle => 'Save all notes and highlights as a SQLite backup file.';

  @override
  String get importNotesTitle => 'Import Notes';

  @override
  String get importNotesSubtitle => 'Merge notes from a backup file. Never overwrites newer local edits.';

  @override
  String get notAvailableInBrowser => 'Not available in the browser.';

  @override
  String get notesExportedMessage => 'Notes exported.';

  @override
  String notesExportFailedMessage(Object error) {
    return 'Export failed: $error';
  }

  @override
  String notesImportAllUpToDate(int total) {
    return 'Import finished — all $total notes were already up to date.';
  }

  @override
  String notesImportApplied(int applied, int total) {
    return 'Imported $applied of $total notes.';
  }

  @override
  String notesImportAppliedWithUpToDate(int applied, int total, int upToDate) {
    return 'Imported $applied of $total notes ($upToDate already up to date).';
  }

  @override
  String notesCleanupRemoved(int count) {
    return 'Removed $count old deleted notes.';
  }

  @override
  String get notesCleanupNothing => 'No old deleted notes needed cleanup yet.';

  @override
  String notesCleanupFailed(Object error) {
    return 'Cleanup failed: $error';
  }

  @override
  String get notesResetDialogTitle => 'Reset all notes?';

  @override
  String get notesResetDialogSignedIn => 'This removes every saved note and highlight from this device only. Notes synced to Google Drive will download again on the next sync — sign out first to keep this device empty.';

  @override
  String get notesResetDialogLocal => 'This permanently deletes every saved note and highlight on this device.';

  @override
  String get deleteAllAction => 'Delete all';

  @override
  String get notesAllDeletedMessage => 'All notes deleted from this device.';

  @override
  String notesResetFailed(Object error) {
    return 'Reset failed: $error';
  }

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSoft => 'Soft';

  @override
  String get themeBlack => 'Black';

  @override
  String get themeWhite => 'White';

  @override
  String get themeBlue => 'Blue';

  @override
  String get themeRed => 'Red';

  @override
  String get bibleLoadErrorParse => 'There was an error parsing the Bible file. Please try a different translation or contact support.';

  @override
  String get bibleLoadErrorOpenForSession => 'There was an error opening the Bible file for this session.';

  @override
  String get bibleLoadErrorImport => 'There was an error importing the Bible file. Please make sure the selected file is a valid XML Bible or exported SQLite translation database.';

  @override
  String get bibleLoadErrorLoad => 'There was an error loading the Bible. Please try a different translation or contact support.';

  @override
  String get readerSortAlphabeticallyTooltip => 'Sort alphabetically';

  @override
  String get readerSortCanonicalTooltip => 'Show canonical order';

  @override
  String get pickChapterPrompt => 'Pick a chapter.';

  @override
  String get pickChapterOrVersePrompt => 'Pick a chapter and optionally a verse.';

  @override
  String savedAnnotationsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved Annotations',
      one: 'Saved Annotation',
    );
    return '$_temp0';
  }

  @override
  String get savedHighlightLabel => 'Saved highlight';

  @override
  String versesSelectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses selected',
      one: '1 verse selected',
    );
    return '$_temp0';
  }

  @override
  String get savedNoteBadge => 'saved note';

  @override
  String get savedHighlightBadge => 'saved highlight';

  @override
  String get verseCopiedMessage => 'Verse copied.';

  @override
  String highlightSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Highlights saved for $count verses.',
      one: 'Highlight saved.',
    );
    return '$_temp0';
  }

  @override
  String highlightRemovedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Highlights removed.',
      one: 'Highlight removed.',
    );
    return '$_temp0';
  }

  @override
  String get introductionLabel => 'Introduction';

  @override
  String get strongsLabel => 'Strong\'s';

  @override
  String get strongsHebrew => 'Hebrew';

  @override
  String get strongsGreek => 'Greek';

  @override
  String get strongsPronunciation => 'Pronunciation';

  @override
  String get strongsOrigin => 'Origin';

  @override
  String get strongsDefinition => 'Definition';

  @override
  String get strongsKjvUsage => 'KJV renderings';

  @override
  String get strongsFindVerses => 'Find all verses';

  @override
  String get strongsWordsTitle => 'Strong\'s words';

  @override
  String get strongsWordsHint => 'Tap a word to look it up.';

  @override
  String get strongsLexiconCredit => 'Strong\'s dictionary text (James Strong, 1890/1894) is in the public domain, prepared for digital use by OpenScriptures, David Troidl, David Instone-Brewer and Ulrik Petersen.';

  @override
  String strongsNoEntry(String id) {
    return 'No dictionary entry for $id.';
  }

  @override
  String strongsConcordanceTitle(String id) {
    return 'Verses with Strong $id';
  }

  @override
  String get settingsBookNamesTitle => 'Book names';

  @override
  String get settingsBookNamesSubtitle => 'Choose where the names of the Bible books come from.';

  @override
  String get bookNamesFromTranslation => 'From the translation';

  @override
  String get bookNamesAppLanguage => 'App language';

  @override
  String get bookNamesBoth => 'Both';

  @override
  String get noteDetailsTitle => 'Note Details';

  @override
  String get highlightDetailsTitle => 'Highlight Details';

  @override
  String get openInReaderAction => 'Open in Reader';

  @override
  String get newNoteTitle => 'New Note';

  @override
  String get editNoteTitle => 'Edit Note';

  @override
  String removeVerseDescription(Object reference) {
    return '$reference will be unlinked from this note.';
  }

  @override
  String translationNotInstalledOpeningIn(Object translation, Object fallback) {
    return '\"$translation\" is not installed. Opening in $fallback.';
  }

  @override
  String translationNotInstalledOpeningCurrent(Object translation) {
    return '\"$translation\" is not installed. Opening in the current translation.';
  }

  @override
  String get couldNotOpenReferenceMessage => 'Failed to open reference.';

  @override
  String get notesEmptyMessage => 'No saved notes or highlights yet. Select a verse in the reader to create one.';

  @override
  String get notesNoMatchMessage => 'No notes match your search or filters.';

  @override
  String get clearFiltersAction => 'Clear filters';

  @override
  String get deleteNoteDescription => 'This note and all its linked verses will be permanently removed.';

  @override
  String get failedToDeleteNote => 'Failed to delete note.';

  @override
  String failedToLoadNotes(Object error) {
    return 'Failed to load notes: $error';
  }

  @override
  String get notesTitle => 'Notes';

  @override
  String get searchNotesTooltip => 'Search notes';

  @override
  String get searchNotesHint => 'Search notes, tags, or a verse like John 3:16';

  @override
  String get filterTypeLabel => 'Type';

  @override
  String get filterTranslationLabel => 'Translation';

  @override
  String get filterTagsLabel => 'Tags';

  @override
  String downloadOnlyHttps(Object scheme) {
    return 'Downloads must use https:// (got \"$scheme://\").';
  }

  @override
  String downloadTooLarge(int limit) {
    return 'The file is larger than the $limit MB download limit.';
  }

  @override
  String downloadExceededLimit(int limit) {
    return 'The download exceeded the $limit MB limit and was aborted.';
  }

  @override
  String get downloadTimedOut => 'Timed out. Please check your internet connection and try again.';

  @override
  String downloadRequestFailed(Object error) {
    return 'The request failed: $error';
  }

  @override
  String get downloadIntegrityFailed => 'The downloaded file failed its integrity check (SHA-256 mismatch). It may have been corrupted or tampered with — please try again.';

  @override
  String translationNotFoundMessage(Object id) {
    return 'Translation $id not found.';
  }

  @override
  String get onlyImportedCanBeDeleted => 'Only imported translations can be deleted.';

  @override
  String get importedMustBeDeleted => 'Imported translations must be deleted, not removed as downloads.';

  @override
  String get bundledCannotBeRemoved => 'Bundled translations cannot be removed.';

  @override
  String get importFileMissing => 'Selected Bible file does not exist.';

  @override
  String get importNoBooks => 'The selected file did not contain any Bible books.';

  @override
  String get importInvalidAbbreviation => 'Please enter a valid abbreviation.';

  @override
  String get importSqliteNoBooks => 'The selected SQLite database did not contain any Bible books.';

  @override
  String importAbbreviationExists(Object abbreviation) {
    return 'A translation with the abbreviation $abbreviation already exists.';
  }

  @override
  String get archiveTooLarge => 'This ZIP file declares more uncompressed data than the app allows and was rejected.';

  @override
  String get archiveInvalid => 'This ZIP file could not be opened. The archive appears to be invalid or corrupted.';

  @override
  String get archiveNotText => 'This file could not be decoded as Bible text.';

  @override
  String get archiveUsfmUnsupported => 'This ZIP contains USFM files, but USFM import is not connected yet. Please use a USFX ZIP or XML translation instead.';

  @override
  String get archiveNoXml => 'This ZIP file did not contain a supported Bible XML file.';

  @override
  String noDownloadArtifactMessage(Object name) {
    return 'No supported download is available for $name.';
  }

  @override
  String sessionReadUnavailableMessage(Object name) {
    return 'Opening $name for this session is not available yet. Download it first instead.';
  }

  @override
  String remoteNoBooksMessage(Object name) {
    return 'The translation $name did not contain any Bible books.';
  }

  @override
  String downloadedSqliteNoBooksMessage(Object id) {
    return 'The downloaded translation $id did not contain any Bible books.';
  }

  @override
  String get menuPrayerList => 'Prayer List';

  @override
  String get prayerRemoved => 'Removed from your prayer list';

  @override
  String get prayerUndo => 'Undo';

  @override
  String get prayerEmptyTitle => 'Your prayer list is empty';

  @override
  String get verseOfDayTitle => 'Verse of the Day';

  @override
  String get verseOfDayReadInContext => 'Read in context';

  @override
  String get verseOfDayCopy => 'Copy verse';

  @override
  String get verseOfDayCopied => 'Verse copied';

  @override
  String get verseOfDayLoadError => 'Today\'s verse could not be loaded. Please try again.';

  @override
  String get verseOfDayUnavailable => 'Today\'s verse is not available right now.';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeContinueReading => 'Continue reading';

  @override
  String get verseOfDayShare => 'Share verse';

  @override
  String get verseOfDayPreviousDays => 'Previous days';

  @override
  String get verseOfDayPreviousDay => 'Previous day';

  @override
  String get verseOfDayNextDay => 'Next day';

  @override
  String get verseOfDayPickDate => 'Choose a date';

  @override
  String get verseOfDayToday => 'Today';

  @override
  String get verseOfDayYesterday => 'Yesterday';

  @override
  String get verseOfDayDayUnavailable => 'This day\'s verse is not available.';

  @override
  String get prayerEmptyMessage => 'Add the people, events and requests you want to remember in prayer. Swipe a prayer left to remove it.';

  @override
  String prayerTabPraying(int count) {
    return 'Praying ($count)';
  }

  @override
  String prayerTabAnswered(int count) {
    return 'Answered ($count)';
  }

  @override
  String get prayerAddAction => 'Add prayer';

  @override
  String get prayerStartPrayingTitle => 'Time to pray';

  @override
  String get prayerStartPraying => 'Start';

  @override
  String prayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prayers',
      one: '1 prayer',
    );
    return '$_temp0';
  }

  @override
  String prayerAnsweredOn(String date) {
    return 'Answered $date';
  }

  @override
  String get prayerAnsweredEmptyTitle => 'No answered prayers yet';

  @override
  String get prayerAnsweredEmptyMessage => 'When a prayer is answered, mark it as answered and it moves here: a record of God\'s faithfulness.';

  @override
  String get prayerNewTitle => 'New prayer';

  @override
  String get prayerEditTitle => 'Prayer';

  @override
  String get prayerNotFound => 'This prayer was removed.';

  @override
  String get prayerTitleLabel => 'Prayer';

  @override
  String get prayerTitleHint => 'Who or what are you praying for?';

  @override
  String get prayerDetailsLabel => 'Details';

  @override
  String get prayerDetailsHint => 'Anything you want to remember (optional)';

  @override
  String get prayerVerseAdd => 'Add a verse';

  @override
  String get prayerVerseRemove => 'Remove verse';

  @override
  String get prayerVerseShow => 'Read this passage';

  @override
  String get prayerVerseChange => 'Change';

  @override
  String get prayerBackToPrayer => 'Back to prayer';

  @override
  String get prayerMarkAnswered => 'Mark as answered';

  @override
  String get prayerMoveBack => 'Move back to praying';

  @override
  String get prayerDelete => 'Delete prayer';

  @override
  String get prayerAnswerEdit => 'Edit answer';

  @override
  String get prayerAnswerDialogTitle => 'How was it answered?';

  @override
  String get prayerAnswerDialogHint => 'Optional';

  @override
  String get prayerDiscardTitle => 'Discard your changes?';

  @override
  String get prayerDiscardAction => 'Discard';

  @override
  String get prayerKeepEditing => 'Keep editing';

  @override
  String prayerProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get prayerAmen => 'Amen';

  @override
  String get prayerNext => 'Next';

  @override
  String get prayerAnsweredAction => 'Answered';

  @override
  String get prayerSessionNone => 'Come back whenever you are ready to pray.';

  @override
  String prayerSessionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You prayed for $count prayers.',
      one: 'You prayed for 1 prayer.',
    );
    return '$_temp0';
  }

  @override
  String get prayerSessionClose => 'Done';

  @override
  String get prayerReminderTitle => 'Daily reminder';

  @override
  String get prayerReminderSubtitle => 'A notification each day to pray';

  @override
  String get prayerReminderTime => 'Time';

  @override
  String get prayerReminderDenied => 'Notifications are off for From Gravel Hill Bible. Allow them in your device settings to get the reminder.';

  @override
  String get prayerReminderNotificationTitle => 'Time to pray';

  @override
  String get prayerReminderNotificationBody => 'Take a moment with your prayer list.';

  @override
  String get prayerSelectionAction => 'Pray';

  @override
  String get menuVersesOfTheDay => 'Verse of the Day';

  @override
  String get menuHelp => 'Help';

  @override
  String get menuDonate => 'Donate';

  @override
  String get menuGitHubRepository => 'GitHub Repository';

  @override
  String get comingSoonFeatureFallback => 'Feature';

  @override
  String comingSoonTitle(Object title) {
    return '$title is not built yet.';
  }

  @override
  String get comingSoonBody => 'This menu entry is now routed intentionally instead of pointing to a missing screen.';

  @override
  String get otherPageTitle => 'Other Page';

  @override
  String get otherPageBody => 'This page is not part of the bottom tabs';

  @override
  String downloadHttpError(int code) {
    return 'The server responded with an error (HTTP $code).';
  }

  @override
  String get downloadConnectionFailed => 'Could not connect. Please check your internet connection and try again.';

  @override
  String get syncReconnectHint => 'Tap Sync now to reconnect Google Drive.';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get termsOfServiceTitle => 'Terms of service';

  @override
  String get webSyncIntroTitle => 'Keep your notes safe?';

  @override
  String get webSyncIntroWhy => 'Sign in with Google to back up your notes and highlights and keep them the same on all your devices. In the web app this matters most: notes are stored in this browser, so clearing its browsing data would delete them.';

  @override
  String get webSyncIntroPrivacy => 'They are saved only in a private app folder in your own Google Drive. The app can\'t see your other files, and there is no From Gravel Hill Bible server.';

  @override
  String get webSyncIntroLater => 'You can turn this on any time in Settings → Sync.';

  @override
  String get notNowAction => 'Not now';

  @override
  String syncSignedInAs(Object email) {
    return 'Signed in as $email. Your notes will sync.';
  }

  @override
  String get prayerBackupExport => 'Export prayer list';

  @override
  String get prayerBackupImport => 'Import prayer list';

  @override
  String get prayerBackupHint => 'Save your prayer list to a file, or add names from a file. A text file with one name per line also works.';

  @override
  String get prayerBackupSubject => 'Prayer list';

  @override
  String get prayerBackupExported => 'Prayer list exported.';

  @override
  String get prayerBackupEmpty => 'Your prayer list is empty, so there is nothing to export.';

  @override
  String prayerBackupExportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get prayerBackupInvalid => 'This file is not a prayer list. Use a file exported from this app, or a text file with one name per line.';

  @override
  String prayerBackupImportFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String prayerBackupImportApplied(int applied, int total) {
    return 'Imported $applied of $total entries.';
  }

  @override
  String prayerBackupImportNothing(int total) {
    return 'Nothing new: all $total entries are already on your list.';
  }

  @override
  String get addToNoteAction => 'Add to Note';

  @override
  String get addToNoteTooltip => 'Add to an existing note';

  @override
  String get addToNoteCardAction => 'Add';

  @override
  String get alreadyInNoteLabel => 'Already added';

  @override
  String addedToNoteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses added to note.',
      one: 'Verse added to note.',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInNoteMessage => 'Already in this note.';

  @override
  String get addToNoteEmptyMessage => 'No notes yet. Use Note to start one.';

  @override
  String get addToNoteFailed => 'Couldn\'t add to the note. Please try again.';

  @override
  String get menuMemoryGame => 'Memory Game';

  @override
  String get syncTypeMemoryVerses => 'Memory verses';

  @override
  String get syncTypeMemoryVersesSubtitle => 'Verses you are memorizing, with tags, progress and streak';

  @override
  String get deleteDataMemoryVersesHint => 'Includes game progress and your streak';

  @override
  String get memorizeAction => 'Memorize';

  @override
  String memoryVerseLimit(int count) {
    return 'A memory verse can hold up to $count verses';
  }

  @override
  String get memoryOneBookOnly => 'Choose verses from one book to memorize';

  @override
  String get memoryAddTitle => 'Add memory verse';

  @override
  String get memoryChoosePassage => 'Choose a verse';

  @override
  String get memoryThroughVerse => 'Through verse';

  @override
  String get memoryWhichVerses => 'Which verses?';

  @override
  String get memoryTagsLabel => 'Tags';

  @override
  String get memoryTagsHint => 'Add a tag, like Comfort or Psalms';

  @override
  String get memoryTextUnavailable => 'This passage isn’t in a Bible on this device.';

  @override
  String get memoryAddedMessage => 'Added to Memory Game';

  @override
  String get memoryAlreadySavedMessage => 'Already in Memory Game';

  @override
  String get memoryOpenAction => 'Open';

  @override
  String get memoryEmptyTitle => 'No memory verses yet';

  @override
  String get memoryEmptyMessage => 'Select verses in the Bible and tap Memorize, or add one here.';

  @override
  String get memoryAddVerseAction => 'Add verse';

  @override
  String get memoryPlayAction => 'Play';

  @override
  String get memoryAllTags => 'All';

  @override
  String memoryDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses to review',
      one: '1 verse to review',
      zero: 'Nothing due for review',
    );
    return '$_temp0';
  }

  @override
  String memoryNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new verses',
      one: '1 new verse',
    );
    return '$_temp0';
  }

  @override
  String memoryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String memoryXpToday(int xp, int goal) {
    return '$xp / $goal XP today';
  }

  @override
  String memoryMasteredCount(int count) {
    return '$count memorized';
  }

  @override
  String get memoryModeMixed => 'Mixed';

  @override
  String get memoryModeFillBlanks => 'Fill in the blanks';

  @override
  String get memoryModeWordOrder => 'Word order';

  @override
  String get memoryModeTypeIt => 'Type it';

  @override
  String get memoryStatusNew => 'New';

  @override
  String get memoryStatusDue => 'Review today';

  @override
  String memoryStatusDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review in $count days',
      one: 'Review tomorrow',
    );
    return '$_temp0';
  }

  @override
  String memoryLevelSemantics(int level, int max) {
    return 'Level $level of $max';
  }

  @override
  String get memoryRemovedMessage => 'Memory verse removed';

  @override
  String get memorySettingsTitle => 'Game settings';

  @override
  String get memoryDailyGoalLabel => 'Daily goal';

  @override
  String memoryXpAmount(int xp) {
    return '$xp XP';
  }

  @override
  String get memoryHeartsLabel => 'Hearts';

  @override
  String get memoryHeartsSubtitle => 'Each mistake costs a heart; the game ends when they run out';

  @override
  String get memoryNoVersesForTags => 'No memory verses with these tags';

  @override
  String get memoryPractiseVerseAction => 'Practise this verse';

  @override
  String memoryPlayedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count times',
      one: 'Played once',
      zero: 'Not played yet',
    );
    return '$_temp0';
  }

  @override
  String get memoryLearnTitle => 'Read it through';

  @override
  String get memoryLearnHint => 'Read the verse aloud, then continue.';

  @override
  String get memoryFillTitle => 'Fill in the blanks';

  @override
  String get memoryOrderTitle => 'Put the words in order';

  @override
  String get memoryTypeTitle => 'Type the first letter of each word';

  @override
  String memoryPartOf(int index, int count) {
    return 'Part $index of $count';
  }

  @override
  String get memoryContinue => 'Continue';

  @override
  String get memoryPerfect => 'Perfect!';

  @override
  String get memoryWellDone => 'Well done';

  @override
  String memoryMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
    );
    return '$_temp0';
  }

  @override
  String get memoryOutOfHeartsTitle => 'Out of hearts';

  @override
  String get memoryOutOfHeartsMessage => 'Read the verse once more, then try again.';

  @override
  String get memoryTryAgain => 'Try again';

  @override
  String get memoryDone => 'Done';

  @override
  String get memorySessionCompleteTitle => 'Game complete!';

  @override
  String memoryXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String memoryAccuracy(int percent) {
    return '$percent% right';
  }

  @override
  String memoryLeveledUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses leveled up',
      one: '1 verse leveled up',
    );
    return '$_temp0';
  }

  @override
  String get memoryGoalReached => 'Daily goal reached!';

  @override
  String get memoryQuitTitle => 'Quit this game?';

  @override
  String get memoryQuitMessage => 'The XP you earned so far is kept.';

  @override
  String get memoryQuitAction => 'Quit';

  @override
  String get memoryKeepPlaying => 'Keep playing';

  @override
  String memoryHeartsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts left',
      one: '1 heart left',
    );
    return '$_temp0';
  }

  @override
  String get memoryTypeFieldLabel => 'First letter of the next word';

  @override
  String get memoryBlank => 'Blank';

  @override
  String get memoryCorrect => 'Correct';

  @override
  String get memoryNotQuite => 'Not quite';

  @override
  String get memoryNothingToPlay => 'There are no verses to play here yet.';

  @override
  String get memoryUndo => 'Undo';
}
