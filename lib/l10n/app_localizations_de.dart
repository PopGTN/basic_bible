// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get home => 'Startseite';

  @override
  String get bible => 'Bibel';

  @override
  String get about => 'Über';

  @override
  String get settings => 'Einstellungen';

  @override
  String get aboutDescription => 'From Gravel Hill Bible ist ein kostenloser Bibelleser mit Notizen, Markierungen, Gebetsliste, Vers des Tages, geteilter Ansicht und optionaler Google-Drive-Synchronisierung von Notizen und Einstellungen. Die App wird von From Gravel Hill Enterprises (https://fromgravelhill.ca/) entwickelt und gepflegt und basiert auf Basic Bible, der von PopGTN geschaffenen Open-Source-App.';

  @override
  String get language => 'Sprache';

  @override
  String get theme => 'Thema';

  @override
  String get english => 'Englisch';

  @override
  String get spanish => 'Spanisch';

  @override
  String get french => 'Französisch';

  @override
  String get german => 'Deutsch';

  @override
  String get menu => 'Extras';

  @override
  String get readerFootnotesTooltip => 'Fußnoten und Verweise anzeigen';

  @override
  String get readerNotesTooltip => 'Persönliche Notizen anzeigen';

  @override
  String get savedNoteLabel => 'Gespeicherte Notiz';

  @override
  String get savedNotesLabel => 'Gespeicherte Notizen';

  @override
  String get openAction => 'Öffnen';

  @override
  String get editAction => 'Bearbeiten';

  @override
  String get versionsTitle => 'Versionen';

  @override
  String get searchTranslationsTooltip => 'Übersetzungen suchen';

  @override
  String get importBibleFileAction => 'Bibeldatei importieren';

  @override
  String get clearTranslationCacheAction => 'Übersetzungs-Cache leeren';

  @override
  String get clearTranslationCacheTitle => 'Übersetzungs-Cache leeren?';

  @override
  String get clearTranslationCacheDescription => 'Dadurch werden heruntergeladene Übersetzungsdateien, importierte Quellkopien und veraltete Registereinträge aus dem lokalen App-Speicher entfernt. Mitgelieferte Übersetzungen bleiben verfügbar.';

  @override
  String get clearCacheAction => 'Cache leeren';

  @override
  String get clearedTranslationCacheMessage => 'Übersetzungs-Cache geleert.';

  @override
  String couldNotClearTranslationCache(Object error) {
    return 'Übersetzungs-Cache konnte nicht geleert werden: $error';
  }

  @override
  String get translationsFileTypeLabel => 'Bibeldateien';

  @override
  String unableToLoadTranslations(Object error) {
    return 'Übersetzungen konnten nicht geladen werden: $error';
  }

  @override
  String couldNotSwitchTranslation(Object error) {
    return 'Übersetzung konnte nicht gewechselt werden: $error';
  }

  @override
  String importedTranslationMessage(Object name) {
    return '$name importiert.';
  }

  @override
  String importFailedMessage(Object error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String deleteTranslationTitle(Object name) {
    return '$name löschen?';
  }

  @override
  String get deleteImportedTranslationDescription => 'Dadurch wird die importierte Bibel aus der App-Bibliothek und dem Cache entfernt. Die Originaldatei auf dem Datenträger wird nicht gelöscht.';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get deleteAction => 'Löschen';

  @override
  String deletedTranslationMessage(Object name) {
    return '$name gelöscht.';
  }

  @override
  String couldNotDeleteTranslation(Object error) {
    return 'Übersetzung konnte nicht gelöscht werden: $error';
  }

  @override
  String removeDownloadedTranslationTitle(Object name) {
    return 'Download von $name entfernen?';
  }

  @override
  String get removeDownloadedTranslationDescription => 'Dadurch wird die heruntergeladene Bibel aus dem lokalen App-Speicher entfernt. Sie bleibt in der Bibliothek zum Herunterladen verfügbar, sodass du sie später erneut laden kannst.';

  @override
  String get removeAction => 'Entfernen';

  @override
  String removedLocalDownloadMessage(Object name) {
    return 'Lokaler Download von $name entfernt.';
  }

  @override
  String couldNotRemoveDownload(Object error) {
    return 'Download konnte nicht entfernt werden: $error';
  }

  @override
  String get moreActionsTooltip => 'Weitere Aktionen';

  @override
  String get deleteImportAction => 'Import löschen';

  @override
  String get removeDownloadAction => 'Download entfernen';

  @override
  String get availableOfflineTooltip => 'Offline verfügbar';

  @override
  String get downloadTranslationTooltip => 'Übersetzung herunterladen';

  @override
  String get audioOptionsTooltip => 'Audiooptionen';

  @override
  String get bundledTranslationSource => 'Mitgeliefert';

  @override
  String get downloadedTranslationSource => 'Heruntergeladen';

  @override
  String get downloadableTranslationSource => 'Herunterladbar';

  @override
  String get importedTranslationSource => 'Importiert';

  @override
  String get importBibleTitle => 'Bibel importieren';

  @override
  String unableToPrepareImport(Object error) {
    return 'Import konnte nicht vorbereitet werden: $error';
  }

  @override
  String get translationDetailsTitle => 'Übersetzungsdetails';

  @override
  String get translationDetailsDescription => 'Lege Name, Abkürzung, Sprachcode und Beschreibung fest, bevor der Import gespeichert wird.';

  @override
  String get translationNameLabel => 'Name';

  @override
  String get translationNameHint => 'World English Bible';

  @override
  String get translationNameRequired => 'Gib einen Namen für die Übersetzung ein.';

  @override
  String get translationAbbreviationLabel => 'Abkürzung';

  @override
  String get translationAbbreviationHint => 'WEB';

  @override
  String get translationAbbreviationHelp => 'Wird genauso verwendet wie die mitgelieferten Abkürzungen KJV und ASV.';

  @override
  String get translationAbbreviationRequired => 'Gib eine Abkürzung ein.';

  @override
  String get translationAbbreviationTaken => 'Diese Abkürzung wird bereits verwendet.';

  @override
  String get translationLanguageCodeLabel => 'Sprachcode';

  @override
  String get translationLanguageCodeHint => 'de';

  @override
  String get translationLanguageCodeHelp => 'Verwende einen kurzen Code wie en, es, fr oder de.';

  @override
  String get translationLanguageCodeRequired => 'Gib einen Sprachcode ein.';

  @override
  String get translationDescriptionLabel => 'Beschreibung';

  @override
  String get translationDescriptionHint => 'Importiert aus my_local_bible.xml oder my_translation.sqlite';

  @override
  String get importingAction => 'Wird importiert...';

  @override
  String get importTranslationAction => 'Übersetzung importieren';

  @override
  String detectedFormatLabel(Object format) {
    return 'Erkanntes Format: $format';
  }

  @override
  String booksFoundLabel(int count) {
    return 'Gefundene Bücher: $count';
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
  String get languageFilterLabel => 'Sprache';

  @override
  String get allLanguagesOption => 'Alle Sprachen';

  @override
  String get selectLanguageTitle => 'Sprache auswählen';

  @override
  String get readerFontTitle => 'Schriftart';

  @override
  String get readerFontSystemDefault => 'Systemstandard';

  @override
  String get readerFontSectionDefault => 'Standard';

  @override
  String get readerFontSectionBundled => 'In der App enthalten';

  @override
  String get readerFontSectionImported => 'Deine Schriftarten';

  @override
  String get readerFontSectionInstalled => 'Auf diesem Gerät installiert';

  @override
  String get readerFontImportAction => 'Schriftartdatei importieren';

  @override
  String get readerFontImportHint => 'Wähle eine .ttf- oder .otf-Datei';

  @override
  String get readerFontFileTypeLabel => 'Schriftarten';

  @override
  String get readerFontRemoveTooltip => 'Schriftart entfernen';

  @override
  String readerFontRemoveTitle(Object fontName) {
    return '$fontName entfernen?';
  }

  @override
  String get readerFontRemoveDescription => 'Die importierte Schriftartdatei wird von diesem Gerät gelöscht.';

  @override
  String get readerFontSearchHint => 'Installierte Schriftarten durchsuchen';

  @override
  String get readerFontNoInstalled => 'Keine installierten Schriftarten gefunden.';

  @override
  String readerFontNoMatches(Object query) {
    return 'Keine Schriftart passt zu „$query“.';
  }

  @override
  String get readerFontScanUnsupported => 'Installierte Schriftarten können auf dieser Plattform nicht aufgelistet werden';

  @override
  String get readerFontScanUnsupportedHint => 'Importiere stattdessen eine Schriftartdatei.';

  @override
  String readerFontImported(Object fontName) {
    return '$fontName importiert.';
  }

  @override
  String readerFontLoadFailed(Object fontName) {
    return '$fontName konnte nicht geladen werden.';
  }

  @override
  String get readerFontUnsupportedType => 'Nur .ttf- und .otf-Schriftartdateien können importiert werden.';

  @override
  String get readerFontNotAFont => 'Diese Datei scheint keine gültige Schriftart zu sein.';

  @override
  String get readerFontUnloadable => 'Diese Schriftartdatei konnte nicht geladen werden.';

  @override
  String get readerFontImportFailed => 'Die Schriftart konnte nicht importiert werden.';

  @override
  String readerFontDeleteFailed(Object fontName) {
    return '$fontName konnte nicht entfernt werden.';
  }

  @override
  String get readerFontPreviewSample => 'Am Anfang schuf Gott Himmel und Erde.';

  @override
  String get readerDecreaseTextSize => 'Text verkleinern';

  @override
  String get readerIncreaseTextSize => 'Text vergrößern';

  @override
  String get readerLineSpacingTitle => 'Zeilenabstand';

  @override
  String get readerLineSpacingCompact => 'Eng';

  @override
  String get readerLineSpacingNormal => 'Normal';

  @override
  String get readerLineSpacingRelaxed => 'Locker';

  @override
  String get readerLineSpacingLoose => 'Weit';

  @override
  String get translationAboutAction => 'Über diese Übersetzung';

  @override
  String get translationRightsLicenseLabel => 'Lizenz';

  @override
  String get translationRightsNoticeLabel => 'Urheberrechtshinweis';

  @override
  String get translationRightsPermissionsLabel => 'Berechtigungen';

  @override
  String get translationRightsPublicDomain => 'Gemeinfrei';

  @override
  String get translationRightsViewLicense => 'Lizenz ansehen';

  @override
  String get translationRightsSourceLabel => 'Offizielle Quelle';

  @override
  String get translationRightsNotesAction => 'Vollständige Lizenzhinweise';

  @override
  String get translationRightsDownloadNotPermitted => 'Der Rechteinhaber erlaubt nicht, diese Übersetzung in der App herunterzuladen.';

  @override
  String get translationRightsUnknown => 'Für diese Übersetzung sind keine Urheberrechts- oder Lizenzangaben verfügbar.';

  @override
  String get translationRightsUnknownImported => 'Sie haben diese Übersetzung aus einer Datei importiert, daher hat die App keine Urheberrechts- oder Lizenzangaben dazu. Stellen Sie sicher, dass Sie sie verwenden dürfen.';

  @override
  String get searchBibleHint => 'Bibel durchsuchen';

  @override
  String get clearAction => 'Löschen';

  @override
  String get searchTypePrompt => 'Gib ein Wort oder einen Ausdruck ein, um zu suchen.';

  @override
  String searchFailed(Object error) {
    return 'Suche fehlgeschlagen: $error';
  }

  @override
  String get searchNoResults => 'Keine Verse gefunden.';

  @override
  String searchResultsCapped(int limit) {
    return 'Die ersten $limit Verse werden angezeigt. Füge Wörter hinzu, um die Suche einzugrenzen.';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verse',
      one: '1 Vers',
    );
    return '$_temp0';
  }

  @override
  String get searchScopeAll => 'Ganze Bibel';

  @override
  String get searchScopeOldTestament => 'Altes Testament';

  @override
  String get searchScopeNewTestament => 'Neues Testament';

  @override
  String get searchScopeCurrentBook => 'Dieses Buch';

  @override
  String get searchScopeCurrentChapter => 'Dieses Kapitel';

  @override
  String get splitViewTooltip => 'Geteilte Ansicht';

  @override
  String get closeSplitViewTooltip => 'Geteilte Ansicht schließen';

  @override
  String get paneTranslationTooltip => 'Übersetzung für diesen Bereich';

  @override
  String couldNotLoadTranslation(Object error) {
    return 'Diese Übersetzung konnte nicht geladen werden: $error';
  }

  @override
  String get chapterNotFound => 'Kapitel nicht gefunden';

  @override
  String get noteDateFieldModified => 'Zuletzt geändert';

  @override
  String get noteDateFieldCreated => 'Erstellt';

  @override
  String get noteDateRangeAny => 'Beliebiger Zeitraum';

  @override
  String get noteDateRangeToday => 'Heute';

  @override
  String get noteDateRangePastWeek => 'Letzte Woche';

  @override
  String get noteDateRangePastMonth => 'Letzter Monat';

  @override
  String get noteDateRangePastYear => 'Letztes Jahr';

  @override
  String get noteTypeNote => 'Notiz';

  @override
  String get noteTypeHighlightOnly => 'Nur Markierung';

  @override
  String get notesDateButton => 'Datum';

  @override
  String get notesDateButtonCreated => 'Datum: Erstellt';

  @override
  String notesDateCreatedRange(Object range) {
    return 'Erstellt: $range';
  }

  @override
  String get notesDateShowSection => 'Anzeigen';

  @override
  String get notesDateSortSection => 'Nach Datum (neueste zuerst)';

  @override
  String get linkedVersesTitle => 'Verknüpfte Verse';

  @override
  String get showLessAction => 'Weniger anzeigen';

  @override
  String showAllCountAction(int count) {
    return 'Alle anzeigen (+$count)';
  }

  @override
  String get readFrontMatterAction => 'Lesen';

  @override
  String get boldWordsOfJesusTitle => 'Worte Jesu fett';

  @override
  String get boldWordsOfJesusSubtitle => 'Zeigt die Worte Jesu fett und rot an. Standardmäßig aus, wie bei den meisten Bibeln mit roten Jesusworten.';

  @override
  String get openSourceLicensesTitle => 'Open-Source-Lizenzen';

  @override
  String get openSourceLicensesSubtitle => 'Von dieser App verwendete Bibliotheken und Code';

  @override
  String get exportTranslationHelp => 'Exportiert die SQLite-Datei einer auf diesem Gerät gespeicherten Übersetzung. Lade eine Übersetzung unter Übersetzungen herunter, um sie zu exportieren.';

  @override
  String get noDownloadedTranslationsToExport => 'Keine heruntergeladenen Übersetzungen zum Exportieren.';

  @override
  String get downloadNotificationChannelName => 'Bibel-Downloads';

  @override
  String get downloadNotificationChannelDescription => 'Fortschritt beim Herunterladen von Bibelübersetzungen';

  @override
  String get downloadNotificationStarting => 'Wird gestartet…';

  @override
  String get downloadNotificationInstalling => 'Wird installiert…';

  @override
  String downloadNotificationProgressTitle(Object name) {
    return '$name wird heruntergeladen';
  }

  @override
  String downloadNotificationDoneTitle(Object name) {
    return '$name heruntergeladen';
  }

  @override
  String get downloadNotificationDoneBody => 'Bereit zum Offline-Lesen.';

  @override
  String get downloadNotificationFailedTitle => 'Download fehlgeschlagen';

  @override
  String downloadNotificationFailedBody(Object name) {
    return '$name konnte nicht heruntergeladen werden.';
  }

  @override
  String get playAudioTooltip => 'Audio abspielen';

  @override
  String get splitFollowMainTitle => 'Geteilte Ansicht beim aktuellen Kapitel öffnen';

  @override
  String get splitFollowMainSubtitle => 'Beim Öffnen der geteilten Ansicht beginnt der zweite Bereich jedes Mal beim Kapitel des Hauptlesers. Standardmäßig aus: Der Bereich bleibt, wo du ihn verlassen hast, bis die App neu gestartet wird.';

  @override
  String get searchTooltip => 'Suchen';

  @override
  String get readerOptionsTooltip => 'Leseoptionen';

  @override
  String get relatedContentAction => 'Verwandte Inhalte';

  @override
  String get fontsAndSettingsAction => 'Schriften & Einstellungen';

  @override
  String get continuousScrollingTitle => 'Fortlaufendes Scrollen';

  @override
  String get documentModeTitle => 'Dokumentmodus';

  @override
  String get showNotesAcrossTranslationsTitle => 'Notizen in anderen Übersetzungen anzeigen';

  @override
  String get allSettingsAction => 'Alle Einstellungen';

  @override
  String get retryAction => 'Erneut versuchen';

  @override
  String get addNoteAction => 'Notiz hinzufügen';

  @override
  String get viewAction => 'Ansehen';

  @override
  String get crossReferencesTitle => 'Querverweise';

  @override
  String get noCrossReferences => 'Für diesen Vers sind keine Querverweise verfügbar.';

  @override
  String couldNotParseReference(Object label) {
    return 'Verweis konnte nicht gelesen werden: $label';
  }

  @override
  String get currentTranslationLabel => 'Aktuelle Übersetzung';

  @override
  String get backToDetailsAction => 'Zurück zu den Details';

  @override
  String get backToNoteAction => 'Zurück zur Notiz';

  @override
  String readerErrorMessage(Object error) {
    return 'Fehler: $error';
  }

  @override
  String failedToLoadBible(Object error) {
    return 'Bibel konnte nicht geladen werden: $error';
  }

  @override
  String get shareTextCopied => 'Kopiert, mit einem Link zu diesen Versen.';

  @override
  String get highlightAction => 'Markieren';

  @override
  String get noteAction => 'Notiz';

  @override
  String get copyAction => 'Kopieren';

  @override
  String get shareAction => 'Teilen';

  @override
  String get noteHighlightsEditedFromNote => 'Notiz-Markierungen werden in der Notiz selbst bearbeitet.';

  @override
  String get previewUnavailable => 'Für diesen Verweis ist keine Vorschau verfügbar.';

  @override
  String get openInBibleAction => 'In der Bibel öffnen';

  @override
  String get previousChapterTooltip => 'Vorheriges Kapitel';

  @override
  String get nextChapterTooltip => 'Nächstes Kapitel';

  @override
  String get sourceDetailsTitle => 'Quelldetails';

  @override
  String get quoteSpeakerLabel => 'Sprecher des Zitats';

  @override
  String get lemmaLabel => 'Lemma';

  @override
  String get morphologyLabel => 'Morphologie';

  @override
  String get translationNotAvailable => 'Übersetzung nicht verfügbar.';

  @override
  String get currentTranslationNotAvailable => 'Die aktuelle Übersetzung ist nicht verfügbar.';

  @override
  String get saveNoteFailed => 'Notiz konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get saveAction => 'Speichern';

  @override
  String get noteFieldLabel => 'Notiz';

  @override
  String get noteFieldHint => 'Schreibe hier deine Notiz.';

  @override
  String get primaryVerseTitle => 'Hauptvers';

  @override
  String get removeVerseTitle => 'Vers entfernen?';

  @override
  String get addVerseAction => 'Vers hinzufügen';

  @override
  String get connectedHighlightTitle => 'Verknüpfte Markierung';

  @override
  String get noneOption => 'Keine';

  @override
  String get connectedHighlightDescription => 'Diese Notiz behält eine verknüpfte Markierung auf ihrem Hauptvers.';

  @override
  String get labelsFieldLabel => 'Labels';

  @override
  String get labelsFieldHint => 'Label hinzufügen';

  @override
  String get onlyStandaloneHighlightsRemovable => 'Hier können nur eigenständige Markierungen entfernt werden. Bearbeite eine Notiz, um ihre Markierung zu ändern.';

  @override
  String noteVerseLimit(int count) {
    return 'Notizen können mit bis zu $count Versen gleichzeitig verknüpft werden. Bitte wähle einen kleineren Bereich.';
  }

  @override
  String get deleteAnnotationTitle => 'Löschen?';

  @override
  String get deleteAnnotationDescription => 'Diese Notiz oder Markierung wird dauerhaft entfernt.';

  @override
  String get noReferenceHistory => 'Noch kein Verlauf.';

  @override
  String get recentReferencesTitle => 'Zuletzt geöffnet';

  @override
  String get referencesTitle => 'Bibelstellen';

  @override
  String get historyTooltip => 'Verlauf';

  @override
  String get searchBooksHint => 'Bücher suchen';

  @override
  String get chaptersLabel => 'Kapitel';

  @override
  String goToReference(Object reference) {
    return 'Gehe zu $reference';
  }

  @override
  String versesInChapter(Object chapter) {
    return 'Verse in $chapter';
  }

  @override
  String get keepOneTranslationMessage => 'Mindestens eine Übersetzung muss auf diesem Gerät bleiben. Lade eine andere herunter oder importiere sie, bevor du diese entfernst.';

  @override
  String get hymnsTab => 'Lieder';

  @override
  String get hymnSearchHint => 'Nummer, Titel, Text oder Autor';

  @override
  String get hymnSortTooltip => 'Sortieren';

  @override
  String get hymnSortNumber => 'Nach Nummer';

  @override
  String get hymnSortAlphabetical => 'Alphabetisch';

  @override
  String get hymnFavoritesOnly => 'Favoriten anzeigen';

  @override
  String get hymnShowAll => 'Alle Lieder anzeigen';

  @override
  String get hymnCountLabel => 'Lieder';

  @override
  String get hymnNoResults => 'Keine Lieder passen zu deiner Suche.';

  @override
  String get hymnNoFavorites => 'Noch keine Favoriten. Tippe auf den Stern bei einem Lied.';

  @override
  String get hymnPickHint => 'Wähle ein Lied, um es hier zu lesen.';

  @override
  String get hymnalLoadError => 'Dieses Liederbuch konnte nicht geöffnet werden.';

  @override
  String get hymnChorusLabel => 'Refrain';

  @override
  String get hymnOptionalChorus => 'Optionaler Refrain';

  @override
  String get hymnOptionalVerse => 'Optionale Strophe';

  @override
  String get hymnAddFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get hymnRemoveFavorite => 'Aus Favoriten entfernen';

  @override
  String get hymnCopied => 'Lied kopiert';

  @override
  String get hymnPrint => 'Drucken';

  @override
  String get hymnPrevious => 'Vorheriges Lied';

  @override
  String get hymnNext => 'Nächstes Lied';

  @override
  String get hymnDisplaySettings => 'Anzeige';

  @override
  String get hymnTextSize => 'Textgröße';

  @override
  String get hymnChorusEveryVerse => 'Refrain nach jeder Strophe zeigen';

  @override
  String get hymnChorusEveryVerseSubtitle => 'Wenn aus, erscheint der Refrain einmal nach Strophe 1, wie im gedruckten Buch.';

  @override
  String get hymnShowDetails => 'Autor, Versmaß und Melodie zeigen';

  @override
  String get hymnShowOptional => 'Optionale Strophen und Refrains zeigen';

  @override
  String get hymnAboutBook => 'Über dieses Buch';

  @override
  String get hymnReportConcern => 'Urheberrechtsproblem melden';

  @override
  String get hymnReportUnavailable => 'Die Meldeseite konnte nicht geöffnet werden. Bitte später erneut versuchen.';

  @override
  String get hymnalPublisher => 'Verlag';

  @override
  String get hymnalEdition => 'Ausgabe';

  @override
  String get hymnalIsbn => 'ISBN';

  @override
  String get hymnalCopyright => 'Urheberrecht';

  @override
  String get hymnalPermission => 'Genehmigung';

  @override
  String get hymnalSource => 'Quelle';

  @override
  String get hymnalSourceBundled => 'In der App enthalten';

  @override
  String get hymnalSourceImported => 'Aus einer Datei auf diesem Gerät importiert';

  @override
  String hymnalSourceRepository(String source) {
    return 'Heruntergeladen von $source';
  }

  @override
  String get hymnalSourceBundledShort => 'Enthalten';

  @override
  String get hymnalSourceImportedShort => 'Importiert';

  @override
  String get hymnalSourceRepositoryShort => 'Heruntergeladen';

  @override
  String get hymnalThirdPartyNotice => 'Dieses Buch ist nicht Teil der App. Für die Rechte ist verantwortlich, wer es bereitgestellt hat.';

  @override
  String get hymnalLibraryTitle => 'Liederbücher';

  @override
  String get hymnalManageBooks => 'Liederbücher verwalten';

  @override
  String get hymnalInstalledSection => 'Auf diesem Gerät';

  @override
  String get hymnalAvailableSection => 'Aus Quellen verfügbar';

  @override
  String get hymnalImportFile => 'Liederbuch-Datei importieren';

  @override
  String get hymnalImportSubtitle => 'Liederbuch-JSON-Dateien (.json oder .json.gz)';

  @override
  String hymnalImported(String title) {
    return '„$title“ hinzugefügt';
  }

  @override
  String hymnalImportFailed(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String get hymnalOpenBook => 'Öffnen';

  @override
  String hymnalDeleteTitle(String title) {
    return '„$title“ entfernen?';
  }

  @override
  String get hymnalDeleteMessage => 'Das Buch wird von diesem Gerät entfernt. Deine Favoriten bleiben erhalten, falls du es erneut hinzufügst.';

  @override
  String get hymnalNoRepoBooks => 'Deine Quellen bieten noch keine Liederbücher an.';

  @override
  String get hymnalDownload => 'Herunterladen';

  @override
  String get hymnalDownloaded => 'Installiert';

  @override
  String get hymnalNotDownloadable => 'Nur gelistet – nicht zum Download angeboten';

  @override
  String hymnalDownloadFailed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get manageRepositories => 'Quellen verwalten';

  @override
  String get manageRepositoriesSubtitle => 'Woher Liederbücher heruntergeladen werden können';

  @override
  String get repositoriesTitle => 'Quellen';

  @override
  String get repositoriesIntro => 'Quellen listen Liederbücher zum Herunterladen auf. Die offizielle Quelle wird von den Entwicklern dieser App betrieben, alle anderen von Dritten.';

  @override
  String get repositoryOfficial => 'Offiziell';

  @override
  String get repositoryAdd => 'Quelle hinzufügen';

  @override
  String get repositoryUrlLabel => 'Adresse der Quelle (https://…)';

  @override
  String get repositoryCheck => 'Prüfen';

  @override
  String repositoryAdded(String name) {
    return '„$name“ hinzugefügt';
  }

  @override
  String repositoryAddFailed(String error) {
    return 'Quelle konnte nicht hinzugefügt werden: $error';
  }

  @override
  String get repositoryRefresh => 'Aktualisieren';

  @override
  String get repositoryRemove => 'Entfernen';

  @override
  String repositoryRemoveTitle(String name) {
    return '„$name“ entfernen?';
  }

  @override
  String get repositoryRemoveMessage => 'Von dieser Quelle heruntergeladene Liederbücher werden ebenfalls von diesem Gerät entfernt.';

  @override
  String get repositoryLoadFailed => 'Diese Quelle kann gerade nicht geladen werden.';

  @override
  String repositoryMaintainer(String name) {
    return 'Betreut von $name';
  }

  @override
  String get repositoryOwnerNote => 'Vom Betreiber der Quelle:';

  @override
  String get repositoryDisclaimerTitle => 'Quelle eines Drittanbieters';

  @override
  String get repositoryDisclaimerBody => 'Diese Quelle wird von Dritten betrieben, nicht von den Entwicklern dieser App. Wir hosten, prüfen oder verbreiten ihre Inhalte nicht und können nicht bestätigen, dass der Betreiber sie weitergeben darf. Du bist für deine Downloads verantwortlich. Urheberrechtsprobleme meldest du über „Urheberrechtsproblem melden“ auf der Infoseite des Buches; dies kontaktiert den Betreiber der Quelle.';

  @override
  String get repositoryDisclaimerAccept => 'Mir ist klar, dass diese Inhalte nicht von dieser App stammen';

  @override
  String get legalTitle => 'Rechtliches & Entfernungsanfragen';

  @override
  String get legalSubtitle => 'Inhaltsrechte, Drittquellen und Entfernungsanfragen';

  @override
  String get legalBundledHeading => 'In der App enthaltene Inhalte';

  @override
  String get legalBundledBody => 'Die in der App enthaltenen Liederbücher werden mit Genehmigung ihrer Verlage verbreitet. Urheberrechts- und Genehmigungshinweise stehen auf der Infoseite jedes Buches und werden jedem kopierten, geteilten oder gedruckten Lied beigefügt.';

  @override
  String get legalThirdPartyHeading => 'Quellen von Drittanbietern';

  @override
  String get legalThirdPartyBody => 'Selbst hinzugefügte Quellen werden von anderen betrieben. Ihre Inhalte werden von den Entwicklern dieser App weder gehostet noch geprüft oder verbreitet, und wir garantieren nicht, dass die Betreiber sie weitergeben dürfen. Anfragen zu diesen Inhalten richten sich an den Betreiber der Quelle; der Kontakt steht auf der Infoseite jedes Buches.';

  @override
  String get legalImportedHeading => 'Importierte Dateien';

  @override
  String get legalImportedBody => 'Importierte Dateien bleiben auf deinem Gerät und werden von der App nie geteilt. Importiere nur Dateien, die du nutzen darfst.';

  @override
  String get legalTakedownHeading => 'Entfernungsanfragen';

  @override
  String get legalTakedownBody => 'Wenn du Rechte an Inhalten der App oder der offiziellen Quelle hast und sie entfernen lassen möchtest, sende eine Entfernungsanfrage. Nenne Buch und Liednummern, dein Werk und wie wir dich erreichen. Nach Bestätigung wird der Inhalt aus der offiziellen Quelle zurückgezogen und beim nächsten Aktualisieren der Quellen von den Geräten entfernt.';

  @override
  String get legalReportButton => 'Entfernungsanfrage senden';

  @override
  String hymnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lieder',
      one: '1 Lied',
    );
    return '$_temp0';
  }

  @override
  String get repositoryGuide => 'Wie Quellen funktionieren und wie du eine eigene erstellst';

  @override
  String get hymnalNameTitle => 'Liederbuch benennen';

  @override
  String get hymnalNameLabel => 'Name';

  @override
  String get hymnalNameRequired => 'Bitte einen Namen eingeben';

  @override
  String get hymnalShortNameLabel => 'Kurzname (optional)';

  @override
  String get hymnalShortNameHelper => 'Oben im Liederbereich angezeigt, z. B. BHB';

  @override
  String get hymnalImportAction => 'Importieren';

  @override
  String hymnalImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lieder gefunden.',
      one: '1 Lied gefunden.',
    );
    return '$_temp0';
  }

  @override
  String get hymnalImportReplaces => 'Dieses Buch ist bereits auf dem Gerät. Der Import ersetzt es; deine Favoriten bleiben erhalten.';

  @override
  String get hymnalRename => 'Umbenennen';

  @override
  String get hymnalRenameAction => 'Speichern';

  @override
  String get hymnalImportGuide => 'So importierst du';

  @override
  String get hymnalMakeGuide => 'Eigene Liederbuch-Datei erstellen';

  @override
  String get linkOpenFailed => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get reportChooseRoute => 'Wie möchtest du es senden?';

  @override
  String reportByEmail(String email) {
    return 'E-Mail an $email';
  }

  @override
  String get reportByEmailSubtitle => 'Privat. Öffnet deine E-Mail-App.';

  @override
  String get reportByGitHub => 'GitHub-Issue erstellen';

  @override
  String get reportByGitHubSubtitle => 'Öffentlich: für alle lesbar. Erfordert ein GitHub-Konto.';

  @override
  String reportNoEmailApp(String email) {
    return 'Keine E-Mail-App geöffnet. Schreib an $email.';
  }

  @override
  String get hymnTextSmaller => 'Kleinere Schrift';

  @override
  String get hymnTextLarger => 'Größere Schrift';

  @override
  String get hymnOpenOnNumber => 'Lied öffnen, wenn du seine Nummer eingibst';

  @override
  String get hymnOpenOnNumberSubtitle => 'Wenn du 122 ins Suchfeld tippst, öffnet sich Lied 122. Beginnen längere Nummern gleich (12 → 120–129), öffnet es sich nach einer kurzen Pause.';

  @override
  String get settingsAppStartup => 'App-Start';

  @override
  String get settingsOpenBibleTabTitle => 'Bibel-Tab standardmäßig öffnen';

  @override
  String get settingsOpenBibleTabSubtitle => 'Beim Öffnen der App auf der Bibelseite statt im Tab „Start“ beginnen.';

  @override
  String get settingsBibleViewerSection => 'Bibelleser';

  @override
  String get settingsShowIntroductionsTitle => 'Einleitungen anzeigen';

  @override
  String get settingsShowIntroductionsSubtitle => 'Bucheinleitungen und Vorspann anzeigen, sofern vorhanden.';

  @override
  String get settingsBoldDivineNameTitle => 'Göttlichen Namen fett darstellen (HERR)';

  @override
  String get settingsBoldDivineNameSubtitle => 'Den göttlichen Namen (HERR / Jahwe) fett anzeigen. Standardmäßig aus – einschalten, wenn Ihre Übersetzung ihn kennzeichnet.';

  @override
  String get settingsUnderlineProperNamesTitle => 'Eigennamen unterstreichen';

  @override
  String get settingsUnderlineProperNamesSubtitle => 'Eigennamen unterstreichen, wenn die Quelle sie kennzeichnet.';

  @override
  String get settingsHighlightStrongsTitle => 'Strong-Wörter hervorheben';

  @override
  String get settingsHighlightStrongsSubtitle => 'Wörter unterstreichen und einfärben, die die Quelle mit Strong-Nummern oder anderen Wortmarkierungen verknüpft. Standardmäßig aus.';

  @override
  String get settingsBracketAdditionsTitle => 'Übersetzerzusätze in Klammern setzen';

  @override
  String get settingsBracketAdditionsSubtitle => 'Von Übersetzern ergänzte Wörter in [Klammern] anzeigen. Ausschalten, wenn nur Kursivschrift gewünscht ist.';

  @override
  String get settingsSourceBoldTitle => 'Fettdruck der Quelle verwenden';

  @override
  String get settingsSourceBoldSubtitle => 'Fettdruck-Hervorhebungen des Quellformats beachten, z. B. bei Schlüsselwörtern und ausdrücklich fetten Abschnitten.';

  @override
  String get settingsSourceDetailsTitle => 'Quelldetails anzeigen';

  @override
  String get settingsSourceDetailsSubtitle => 'Studiendaten wie Strong-Nummern, Lemmata, Morphologie und Sprecher von Zitaten im Versdetailblatt anzeigen. Standardmäßig aus.';

  @override
  String get settingsVerseSelectorTitle => 'Verswähler aktivieren';

  @override
  String get settingsVerseSelectorSubtitle => 'Dem Stellenwähler erlauben, bis zur Versauswahl zu gehen, statt nur Kapitel zu wählen. Standardmäßig aus.';

  @override
  String get settingsNotesSection => 'Notizen';

  @override
  String get settingsConfirmUnlinkTitle => 'Vor dem Entfernen verknüpfter Verse nachfragen';

  @override
  String get settingsConfirmUnlinkSubtitle => 'Vor dem Lösen eines Verses von einer Notiz einen Bestätigungsdialog anzeigen.';

  @override
  String get showNotesAcrossTranslationsSubtitle => 'Notizen und Markierungen zu einem Vers auch dann anzeigen, wenn sie in einer anderen Übersetzung gespeichert wurden. Standardmäßig aus.';

  @override
  String get settingsAdvancedTitle => 'Erweitert';

  @override
  String get settingsAdvancedSubtitle => 'Entwicklerwerkzeuge – Übersetzungsdatenbanken exportieren';

  @override
  String get advancedWarning => 'Diese Werkzeuge sind für Entwicklung und Fehlersuche gedacht. Exportierte Datenbankdateien enthalten aufbereitete Bibeltexte – prüfen Sie vor dem Teilen, ob Sie eine Übersetzung weitergeben dürfen.';

  @override
  String get advancedCatalogUrlSaved => 'Katalog-URL der Übersetzungen gespeichert.';

  @override
  String get advancedCatalogUrlReset => 'Katalog-URL der Übersetzungen auf den Standard zurückgesetzt.';

  @override
  String advancedCouldNotSaveCatalog(Object error) {
    return 'Katalog-URL konnte nicht gespeichert werden: $error';
  }

  @override
  String advancedCouldNotResetCatalog(Object error) {
    return 'Katalog-URL konnte nicht zurückgesetzt werden: $error';
  }

  @override
  String get advancedExportHeading => 'Übersetzungsdatenbanken exportieren';

  @override
  String get advancedWebExportNotice => 'Browser-Versionen können Übersetzungen lesen und zwischenspeichern, aber der Export zwischengespeicherter Datenbankdateien ist im Web noch nicht möglich.';

  @override
  String advancedFailedToLoadTranslations(Object error) {
    return 'Übersetzungen konnten nicht geladen werden: $error';
  }

  @override
  String get advancedCatalogTitle => 'Katalog-URL der Übersetzungen';

  @override
  String get advancedCatalogDescription => 'Ersetzt den entfernten JSON-Katalog, aus dem die verfügbaren Übersetzungen geladen werden. Leer lassen oder auf „Zurücksetzen“ tippen, um zur integrierten Standardquelle zurückzukehren.';

  @override
  String get advancedCatalogUrlLabel => 'Katalog-URL';

  @override
  String get advancedCatalogUsingDefault => 'Der integrierte Standard-Katalogendpunkt wird verwendet.';

  @override
  String get advancedCatalogUsingCustom => 'Ein benutzerdefinierter Katalogendpunkt wird verwendet.';

  @override
  String advancedCatalogDefaultLabel(Object url) {
    return 'Standard: $url';
  }

  @override
  String get advancedResetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get advancedCatalogUrlInvalid => 'Geben Sie eine vollständige URL wie https://example.com/catalog.json ein';

  @override
  String get advancedCatalogUrlNeedsHttps => 'Katalog-URLs müssen https:// verwenden (http:// ist nur für localhost erlaubt).';

  @override
  String advancedExportCompleted(Object name) {
    return 'Export für $name abgeschlossen.';
  }

  @override
  String advancedExportFailed(Object error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get exportAction => 'Exportieren';

  @override
  String get syncTitle => 'Synchronisierung';

  @override
  String get syncUnavailableOnWeb => 'Die Google-Synchronisierung ist im Browser nicht verfügbar';

  @override
  String get syncUnavailableOnWebHint => 'Verwenden Sie die mobile oder die Desktop-App, um Notizen zu synchronisieren.';

  @override
  String get syncNotConfigured => 'Die Google-Synchronisierung ist für diese Version nicht eingerichtet';

  @override
  String get syncNotConfiguredHint => 'OAuth-Client-IDs fehlen – siehe docs/google_sync_setup.md.';

  @override
  String get syncSignInTitle => 'Mit Google anmelden';

  @override
  String get syncSignInSubtitle => 'Sichern Sie Notizen, Markierungen, Gebetsliste und Einstellungen in Ihrem eigenen Google Drive und synchronisieren Sie sie samt Ihrer Leseposition zwischen Ihren Geräten.';

  @override
  String get syncModeTitle => 'Synchronisierungsmodus';

  @override
  String get syncModeDescription => 'Automatisch synchronisiert nach Änderungen an Notizen, Gebetsliste oder Einstellungen, beim Öffnen und beim Verlassen der App. Manuell synchronisiert nur, wenn Sie auf „Jetzt synchronisieren“ tippen.';

  @override
  String syncContinueReading(Object place) {
    return '$place auf Ihrem anderen Gerät weiterlesen?';
  }

  @override
  String get syncContinueReadingAction => 'Öffnen';

  @override
  String get syncModeAutomatic => 'Automatisch';

  @override
  String get syncModeManual => 'Manuell';

  @override
  String get syncSyncing => 'Synchronisierung läuft …';

  @override
  String get syncNotSyncedYet => 'Noch nicht synchronisiert';

  @override
  String syncLastSynced(Object when) {
    return 'Zuletzt synchronisiert: $when';
  }

  @override
  String get syncJustNow => 'gerade eben';

  @override
  String syncMinutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String syncHoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String get syncChooseTitle => 'Auswählen, was synchronisiert wird';

  @override
  String get syncChooseEverything => 'Alles';

  @override
  String syncChooseSome(int count, int total) {
    return '$count von $total Elementen';
  }

  @override
  String get syncChooseNothing => 'Nichts';

  @override
  String get syncEverythingTitle => 'Alles synchronisieren';

  @override
  String get syncEverythingSubtitle => 'Schließt auch alles ein, was künftige Versionen synchronisieren.';

  @override
  String get syncTypeNotes => 'Notizen und Markierungen';

  @override
  String get syncTypeNotesSubtitle => 'Deine Notizen, Markierungen und die verknüpften Verse';

  @override
  String get syncTypePrayerList => 'Gebetsliste';

  @override
  String get syncTypePrayerListSubtitle => 'Namen und Anliegen auf deiner Gebetsliste';

  @override
  String get syncTypeSettings => 'Einstellungen';

  @override
  String get syncTypeSettingsSubtitle => 'Design, Sprache und Darstellung des Bibeltexts';

  @override
  String get syncTypeReadingPosition => 'Leseposition';

  @override
  String get syncTypeReadingPositionSubtitle => 'Bietet an, dort weiterzulesen, wo du auf einem anderen Gerät aufgehört hast';

  @override
  String get syncChooseFooter => 'Diese Auswahl gilt nur für dieses Gerät. Wenn du ein Element ausschaltest, wird es hier nicht mehr synchronisiert; die Kopie in deinem Google Drive bleibt erhalten, und Änderungen in der Zwischenzeit werden beim Wiedereinschalten synchronisiert.';

  @override
  String get syncTypeHymnFavorites => 'Lieblingslieder';

  @override
  String get syncTypeHymnFavoritesSubtitle => 'Die Lieder, die du markiert hast, in allen Liederbüchern';

  @override
  String get syncTypeHymnBooks => 'Liederbücher';

  @override
  String get syncTypeHymnBooksSubtitle => 'Welche Bücher du hast. Bücher aus einem Repository werden auf deinen anderen Geräten zum Herunterladen angeboten';

  @override
  String get syncTypeImportedHymnBooks => 'Importierte Liederbuch-Dateien';

  @override
  String get syncTypeImportedHymnBooksSubtitle => 'Kopiert auch Bücher, die du aus einer Datei importiert hast, in dein Google Drive, damit deine anderen Geräte sie herunterladen können. Synchronisiere nur Bücher, die du kopieren darfst.';

  @override
  String get deleteDataTitle => 'Deine Daten löschen';

  @override
  String get deleteDataEntrySubtitle => 'Notizen, Listen und andere Daten von diesem Gerät oder aus deinem Google Drive entfernen';

  @override
  String get deleteDataWhat => 'Was gelöscht wird';

  @override
  String get deleteDataWhere => 'Wo';

  @override
  String get deleteDataHymnBooksHint => 'Heruntergeladene und importierte Bücher und ihre synchronisierten Dateien. Eingebaute Bücher bleiben.';

  @override
  String get deleteDataSettingsHint => 'Auf diesem Gerät werden die Einstellungen zurückgesetzt.';

  @override
  String get deleteDataOnDevice => 'Dieses Gerät';

  @override
  String get deleteDataOnDrive => 'Google Drive';

  @override
  String get deleteDataBoth => 'Beides';

  @override
  String get deleteDataOnDeviceHint => 'Die Kopie in deinem Google Drive bleibt. Die Synchronisierung dieser Elemente wird auf diesem Gerät beendet, sonst würde die nächste Synchronisierung sie zurückbringen.';

  @override
  String get deleteDataOnDriveHint => 'Dieses Gerät behält seine Daten. Die Synchronisierung dieser Elemente wird auf diesem Gerät beendet, sonst würde die nächste Synchronisierung sie wieder hochladen.';

  @override
  String get deleteDataBothHint => 'Wird hier und in deinem Google Drive gelöscht. Andere Geräte, die diese Elemente noch synchronisieren, laden ihre eigene Kopie wieder hoch; lösche sie dort auch oder schalte dort die Synchronisierung aus.';

  @override
  String get deleteDataSignedOutHint => 'Du bist nicht angemeldet, daher können nur die Daten dieses Geräts gelöscht werden.';

  @override
  String get deleteDataAction => 'Löschen';

  @override
  String get deleteDataConfirmTitle => 'Diese Daten löschen?';

  @override
  String deleteDataConfirmBody(String items, String place) {
    return '$items wird gelöscht aus: $place. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get deleteDataDone => 'Gelöscht.';

  @override
  String deleteDataFailed(String error) {
    return 'Nicht alles konnte gelöscht werden: $error';
  }

  @override
  String get hymnalFromOtherDevicesSection => 'Von deinen anderen Geräten';

  @override
  String get hymnalImportedOnOtherDevice => 'Auf einem anderen Gerät importiert';

  @override
  String get hymnalRemoveFromList => 'Aus der Liste entfernen';

  @override
  String get syncNowAction => 'Jetzt synchronisieren';

  @override
  String get signOutAction => 'Abmelden';

  @override
  String get noteStorageTitle => 'Notizspeicher';

  @override
  String get noteStorageCalculating => 'Größe der lokalen Notizdatenbank wird berechnet …';

  @override
  String noteStorageCounts(int active, int deleted) {
    return '$active aktiv • $deleted Löschmarkierungen';
  }

  @override
  String get purgeDeletedNotesTitle => 'Alte gelöschte Notizen entfernen';

  @override
  String get purgeDeletedNotesSubtitle => 'Entfernt Löschmarkierungen, die älter als 30 Tage sind, damit der Speicher ordentlich bleibt, ohne aktive Notizen zu löschen.';

  @override
  String get resetNotesTitle => 'Alle gespeicherten Notizen zurücksetzen';

  @override
  String get resetNotesSubtitle => 'Löscht alle Notizen und Markierungen von diesem Gerät.';

  @override
  String get exportNotesTitle => 'Notizen exportieren';

  @override
  String get exportNotesSubtitle => 'Alle Notizen und Markierungen als SQLite-Sicherungsdatei speichern.';

  @override
  String get importNotesTitle => 'Notizen importieren';

  @override
  String get importNotesSubtitle => 'Notizen aus einer Sicherungsdatei zusammenführen. Neuere lokale Änderungen werden nie überschrieben.';

  @override
  String get notAvailableInBrowser => 'Im Browser nicht verfügbar.';

  @override
  String get notesExportedMessage => 'Notizen exportiert.';

  @override
  String notesExportFailedMessage(Object error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String notesImportAllUpToDate(int total) {
    return 'Import abgeschlossen – alle $total Notizen waren bereits aktuell.';
  }

  @override
  String notesImportApplied(int applied, int total) {
    return '$applied von $total Notizen importiert.';
  }

  @override
  String notesImportAppliedWithUpToDate(int applied, int total, int upToDate) {
    return '$applied von $total Notizen importiert ($upToDate bereits aktuell).';
  }

  @override
  String notesCleanupRemoved(int count) {
    return '$count alte gelöschte Notizen entfernt.';
  }

  @override
  String get notesCleanupNothing => 'Noch keine alten gelöschten Notizen zu bereinigen.';

  @override
  String notesCleanupFailed(Object error) {
    return 'Bereinigung fehlgeschlagen: $error';
  }

  @override
  String get notesResetDialogTitle => 'Alle Notizen zurücksetzen?';

  @override
  String get notesResetDialogSignedIn => 'Dadurch werden alle gespeicherten Notizen und Markierungen nur von diesem Gerät entfernt. Mit Google Drive synchronisierte Notizen werden bei der nächsten Synchronisierung erneut heruntergeladen – melden Sie sich zuerst ab, damit dieses Gerät leer bleibt.';

  @override
  String get notesResetDialogLocal => 'Dadurch werden alle auf diesem Gerät gespeicherten Notizen und Markierungen endgültig gelöscht.';

  @override
  String get deleteAllAction => 'Alle löschen';

  @override
  String get notesAllDeletedMessage => 'Alle Notizen wurden von diesem Gerät gelöscht.';

  @override
  String notesResetFailed(Object error) {
    return 'Zurücksetzen fehlgeschlagen: $error';
  }

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSoft => 'Sanft';

  @override
  String get themeBlack => 'Schwarz';

  @override
  String get themeWhite => 'Weiß';

  @override
  String get themeBlue => 'Blau';

  @override
  String get themeRed => 'Rot';

  @override
  String get bibleLoadErrorParse => 'Beim Verarbeiten der Bibeldatei ist ein Fehler aufgetreten. Bitte versuchen Sie eine andere Übersetzung oder wenden Sie sich an den Support.';

  @override
  String get bibleLoadErrorOpenForSession => 'Beim Öffnen der Bibeldatei für diese Sitzung ist ein Fehler aufgetreten.';

  @override
  String get bibleLoadErrorImport => 'Beim Importieren der Bibeldatei ist ein Fehler aufgetreten. Bitte stellen Sie sicher, dass die ausgewählte Datei eine gültige XML-Bibel oder eine exportierte SQLite-Übersetzungsdatenbank ist.';

  @override
  String get bibleLoadErrorLoad => 'Beim Laden der Bibel ist ein Fehler aufgetreten. Bitte versuchen Sie eine andere Übersetzung oder wenden Sie sich an den Support.';

  @override
  String get readerSortAlphabeticallyTooltip => 'Alphabetisch sortieren';

  @override
  String get readerSortCanonicalTooltip => 'Kanonische Reihenfolge anzeigen';

  @override
  String get pickChapterPrompt => 'Wählen Sie ein Kapitel.';

  @override
  String get pickChapterOrVersePrompt => 'Wählen Sie ein Kapitel und optional einen Vers.';

  @override
  String savedAnnotationsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gespeicherte Anmerkungen',
      one: 'Gespeicherte Anmerkung',
    );
    return '$_temp0';
  }

  @override
  String get savedHighlightLabel => 'Gespeicherte Markierung';

  @override
  String versesSelectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verse ausgewählt',
      one: '1 Vers ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get savedNoteBadge => 'gespeicherte Notiz';

  @override
  String get savedHighlightBadge => 'gespeicherte Markierung';

  @override
  String get verseCopiedMessage => 'Vers kopiert.';

  @override
  String highlightSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Markierungen für $count Verse gespeichert.',
      one: 'Markierung gespeichert.',
    );
    return '$_temp0';
  }

  @override
  String highlightRemovedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Markierungen entfernt.',
      one: 'Markierung entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get introductionLabel => 'Einleitung';

  @override
  String get strongsLabel => 'Strong';

  @override
  String get strongsHebrew => 'Hebräisch';

  @override
  String get strongsGreek => 'Griechisch';

  @override
  String get strongsPronunciation => 'Aussprache';

  @override
  String get strongsOrigin => 'Herkunft';

  @override
  String get strongsDefinition => 'Definition';

  @override
  String get strongsKjvUsage => 'Wiedergaben in der KJV';

  @override
  String get strongsFindVerses => 'Alle Verse finden';

  @override
  String get strongsWordsTitle => 'Strong-Wörter';

  @override
  String get strongsWordsHint => 'Tippe auf ein Wort, um es nachzuschlagen.';

  @override
  String get strongsLexiconCredit => 'Der Text des Strong-Wörterbuchs (James Strong, 1890/1894) ist gemeinfrei und wurde von OpenScriptures, David Troidl, David Instone-Brewer und Ulrik Petersen für die digitale Nutzung aufbereitet.';

  @override
  String strongsNoEntry(String id) {
    return 'Kein Wörterbucheintrag für $id.';
  }

  @override
  String strongsConcordanceTitle(String id) {
    return 'Verse mit Strong $id';
  }

  @override
  String get settingsBookNamesTitle => 'Buchnamen';

  @override
  String get settingsBookNamesSubtitle => 'Legen Sie fest, woher die Namen der Bibelbücher stammen.';

  @override
  String get bookNamesFromTranslation => 'Aus der Übersetzung';

  @override
  String get bookNamesAppLanguage => 'App-Sprache';

  @override
  String get bookNamesBoth => 'Beides';

  @override
  String get noteDetailsTitle => 'Notizdetails';

  @override
  String get highlightDetailsTitle => 'Markierungsdetails';

  @override
  String get openInReaderAction => 'Im Leser öffnen';

  @override
  String get newNoteTitle => 'Neue Notiz';

  @override
  String get editNoteTitle => 'Notiz bearbeiten';

  @override
  String removeVerseDescription(Object reference) {
    return '$reference wird von dieser Notiz gelöst.';
  }

  @override
  String translationNotInstalledOpeningIn(Object translation, Object fallback) {
    return '„$translation“ ist nicht installiert. Wird in $fallback geöffnet.';
  }

  @override
  String translationNotInstalledOpeningCurrent(Object translation) {
    return '„$translation“ ist nicht installiert. Wird in der aktuellen Übersetzung geöffnet.';
  }

  @override
  String get couldNotOpenReferenceMessage => 'Die Stelle konnte nicht geöffnet werden.';

  @override
  String get notesEmptyMessage => 'Noch keine Notizen oder Markierungen gespeichert. Wählen Sie im Leser einen Vers aus, um eine zu erstellen.';

  @override
  String get notesNoMatchMessage => 'Keine Notizen entsprechen Ihrer Suche oder Ihren Filtern.';

  @override
  String get clearFiltersAction => 'Filter zurücksetzen';

  @override
  String get deleteNoteDescription => 'Diese Notiz und alle ihre verknüpften Verse werden endgültig entfernt.';

  @override
  String get failedToDeleteNote => 'Die Notiz konnte nicht gelöscht werden.';

  @override
  String failedToLoadNotes(Object error) {
    return 'Notizen konnten nicht geladen werden: $error';
  }

  @override
  String get notesTitle => 'Notizen';

  @override
  String get searchNotesTooltip => 'Notizen durchsuchen';

  @override
  String get searchNotesHint => 'Notizen, Tags oder einen Vers wie Johannes 3,16 suchen';

  @override
  String get filterTypeLabel => 'Typ';

  @override
  String get filterTranslationLabel => 'Übersetzung';

  @override
  String get filterTagsLabel => 'Tags';

  @override
  String downloadOnlyHttps(Object scheme) {
    return 'Downloads müssen https:// verwenden (erhalten: „$scheme://“).';
  }

  @override
  String downloadTooLarge(int limit) {
    return 'Die Datei überschreitet das Downloadlimit von $limit MB.';
  }

  @override
  String downloadExceededLimit(int limit) {
    return 'Der Download hat das Limit von $limit MB überschritten und wurde abgebrochen.';
  }

  @override
  String get downloadTimedOut => 'Zeitüberschreitung. Bitte prüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String downloadRequestFailed(Object error) {
    return 'Die Anfrage ist fehlgeschlagen: $error';
  }

  @override
  String get downloadIntegrityFailed => 'Die heruntergeladene Datei hat die Integritätsprüfung nicht bestanden (SHA-256 stimmt nicht überein). Sie ist möglicherweise beschädigt oder manipuliert – bitte versuchen Sie es erneut.';

  @override
  String translationNotFoundMessage(Object id) {
    return 'Übersetzung $id nicht gefunden.';
  }

  @override
  String get onlyImportedCanBeDeleted => 'Nur importierte Übersetzungen können gelöscht werden.';

  @override
  String get importedMustBeDeleted => 'Importierte Übersetzungen müssen gelöscht werden und können nicht wie Downloads entfernt werden.';

  @override
  String get bundledCannotBeRemoved => 'Mitgelieferte Übersetzungen können nicht entfernt werden.';

  @override
  String get importFileMissing => 'Die ausgewählte Bibeldatei existiert nicht.';

  @override
  String get importNoBooks => 'Die ausgewählte Datei enthielt keine Bibelbücher.';

  @override
  String get importInvalidAbbreviation => 'Bitte geben Sie eine gültige Abkürzung ein.';

  @override
  String get importSqliteNoBooks => 'Die ausgewählte SQLite-Datenbank enthielt keine Bibelbücher.';

  @override
  String importAbbreviationExists(Object abbreviation) {
    return 'Eine Übersetzung mit der Abkürzung $abbreviation existiert bereits.';
  }

  @override
  String get archiveTooLarge => 'Diese ZIP-Datei gibt mehr unkomprimierte Daten an, als die App zulässt, und wurde abgelehnt.';

  @override
  String get archiveInvalid => 'Diese ZIP-Datei konnte nicht geöffnet werden. Das Archiv scheint ungültig oder beschädigt zu sein.';

  @override
  String get archiveNotText => 'Diese Datei konnte nicht als Bibeltext dekodiert werden.';

  @override
  String get archiveUsfmUnsupported => 'Dieses ZIP enthält USFM-Dateien, aber der USFM-Import ist noch nicht verfügbar. Verwenden Sie stattdessen ein USFX-ZIP oder eine XML-Übersetzung.';

  @override
  String get archiveNoXml => 'Diese ZIP-Datei enthielt keine unterstützte Bibel-XML-Datei.';

  @override
  String noDownloadArtifactMessage(Object name) {
    return 'Für $name ist kein unterstützter Download verfügbar.';
  }

  @override
  String sessionReadUnavailableMessage(Object name) {
    return '$name kann noch nicht nur für diese Sitzung geöffnet werden. Laden Sie sie stattdessen zuerst herunter.';
  }

  @override
  String remoteNoBooksMessage(Object name) {
    return 'Die Übersetzung $name enthielt keine Bibelbücher.';
  }

  @override
  String downloadedSqliteNoBooksMessage(Object id) {
    return 'Die heruntergeladene Übersetzung $id enthielt keine Bibelbücher.';
  }

  @override
  String get menuPrayerList => 'Gebetsliste';

  @override
  String get prayerRemoved => 'Aus deiner Gebetsliste entfernt';

  @override
  String get prayerUndo => 'Rückgängig';

  @override
  String get prayerEmptyTitle => 'Deine Gebetsliste ist leer';

  @override
  String get verseOfDayTitle => 'Vers des Tages';

  @override
  String get verseOfDayReadInContext => 'Im Zusammenhang lesen';

  @override
  String get verseOfDayCopy => 'Vers kopieren';

  @override
  String get verseOfDayCopied => 'Vers kopiert';

  @override
  String get verseOfDayLoadError => 'Der heutige Vers konnte nicht geladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get verseOfDayUnavailable => 'Der heutige Vers ist gerade nicht verfügbar.';

  @override
  String get homeGreetingMorning => 'Guten Morgen';

  @override
  String get homeGreetingAfternoon => 'Guten Tag';

  @override
  String get homeGreetingEvening => 'Guten Abend';

  @override
  String get homeContinueReading => 'Weiterlesen';

  @override
  String get verseOfDayShare => 'Vers teilen';

  @override
  String get verseOfDayPreviousDays => 'Vorherige Tage';

  @override
  String get verseOfDayPreviousDay => 'Vorheriger Tag';

  @override
  String get verseOfDayNextDay => 'Nächster Tag';

  @override
  String get verseOfDayPickDate => 'Datum wählen';

  @override
  String get verseOfDayToday => 'Heute';

  @override
  String get verseOfDayYesterday => 'Gestern';

  @override
  String get verseOfDayDayUnavailable => 'Der Vers für diesen Tag ist nicht verfügbar.';

  @override
  String get prayerEmptyMessage => 'Füge Menschen, Ereignisse und Anliegen hinzu, an die du im Gebet denken möchtest. Wische ein Gebet nach links, um es zu entfernen.';

  @override
  String prayerTabPraying(int count) {
    return 'Im Gebet ($count)';
  }

  @override
  String prayerTabAnswered(int count) {
    return 'Erhört ($count)';
  }

  @override
  String get prayerAddAction => 'Gebet hinzufügen';

  @override
  String get prayerStartPrayingTitle => 'Zeit zum Beten';

  @override
  String get prayerStartPraying => 'Beginnen';

  @override
  String prayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gebete',
      one: '1 Gebet',
    );
    return '$_temp0';
  }

  @override
  String prayerAnsweredOn(String date) {
    return 'Erhört am $date';
  }

  @override
  String get prayerAnsweredEmptyTitle => 'Noch keine erhörten Gebete';

  @override
  String get prayerAnsweredEmptyMessage => 'Wenn ein Gebet erhört wird, markiere es als erhört; es kommt dann hierher, als Erinnerung an Gottes Treue.';

  @override
  String get prayerNewTitle => 'Neues Gebet';

  @override
  String get prayerEditTitle => 'Gebet';

  @override
  String get prayerNotFound => 'Dieses Gebet wurde entfernt.';

  @override
  String get prayerTitleLabel => 'Gebet';

  @override
  String get prayerTitleHint => 'Für wen oder was betest du?';

  @override
  String get prayerDetailsLabel => 'Details';

  @override
  String get prayerDetailsHint => 'Was du dir merken möchtest (optional)';

  @override
  String get prayerVerseAdd => 'Vers hinzufügen';

  @override
  String get prayerVerseRemove => 'Vers entfernen';

  @override
  String get prayerVerseShow => 'Diese Stelle lesen';

  @override
  String get prayerVerseChange => 'Ändern';

  @override
  String get prayerBackToPrayer => 'Zurück zum Gebet';

  @override
  String get prayerMarkAnswered => 'Als erhört markieren';

  @override
  String get prayerMoveBack => 'Wieder ins Gebet nehmen';

  @override
  String get prayerDelete => 'Gebet löschen';

  @override
  String get prayerAnswerEdit => 'Antwort bearbeiten';

  @override
  String get prayerAnswerDialogTitle => 'Wie wurde es erhört?';

  @override
  String get prayerAnswerDialogHint => 'Optional';

  @override
  String get prayerDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get prayerDiscardAction => 'Verwerfen';

  @override
  String get prayerKeepEditing => 'Weiter bearbeiten';

  @override
  String prayerProgress(int current, int total) {
    return '$current von $total';
  }

  @override
  String get prayerAmen => 'Amen';

  @override
  String get prayerNext => 'Weiter';

  @override
  String get prayerAnsweredAction => 'Erhört';

  @override
  String get prayerSessionNone => 'Komm wieder, wenn du bereit bist zu beten.';

  @override
  String prayerSessionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast für $count Anliegen gebetet.',
      one: 'Du hast für 1 Anliegen gebetet.',
    );
    return '$_temp0';
  }

  @override
  String get prayerSessionClose => 'Fertig';

  @override
  String get prayerReminderTitle => 'Tägliche Erinnerung';

  @override
  String get prayerReminderSubtitle => 'Jeden Tag eine Benachrichtigung zum Beten';

  @override
  String get prayerReminderTime => 'Uhrzeit';

  @override
  String get prayerReminderDenied => 'Benachrichtigungen sind für From Gravel Hill Bible ausgeschaltet. Erlaube sie in den Geräteeinstellungen, um die Erinnerung zu erhalten.';

  @override
  String get prayerReminderNotificationTitle => 'Zeit zum Beten';

  @override
  String get prayerReminderNotificationBody => 'Nimm dir einen Moment für deine Gebetsliste.';

  @override
  String get prayerSelectionAction => 'Beten';

  @override
  String get menuVersesOfTheDay => 'Vers des Tages';

  @override
  String get menuHelp => 'Hilfe';

  @override
  String get menuDonate => 'Spenden';

  @override
  String get menuGitHubRepository => 'GitHub-Repository';

  @override
  String get comingSoonFeatureFallback => 'Funktion';

  @override
  String comingSoonTitle(Object title) {
    return '$title ist noch nicht verfügbar.';
  }

  @override
  String get comingSoonBody => 'Dieser Menüeintrag wird jetzt gezielt umgeleitet, statt auf einen fehlenden Bildschirm zu verweisen.';

  @override
  String get otherPageTitle => 'Andere Seite';

  @override
  String get otherPageBody => 'Diese Seite gehört nicht zu den unteren Tabs';

  @override
  String downloadHttpError(int code) {
    return 'Der Server hat mit einem Fehler geantwortet (HTTP $code).';
  }

  @override
  String get downloadConnectionFailed => 'Keine Verbindung möglich. Bitte prüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String get syncReconnectHint => 'Tippen Sie auf „Jetzt synchronisieren“, um Google Drive erneut zu verbinden.';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get termsOfServiceTitle => 'Nutzungsbedingungen';

  @override
  String get webSyncIntroTitle => 'Notizen sichern?';

  @override
  String get webSyncIntroWhy => 'Melden Sie sich mit Google an, um Ihre Notizen und Markierungen zu sichern und auf allen Geräten gleich zu halten. In der Web-App ist das besonders wichtig: Notizen werden in diesem Browser gespeichert, und das Löschen der Browserdaten würde sie entfernen.';

  @override
  String get webSyncIntroPrivacy => 'Sie werden nur in einem privaten App-Ordner in Ihrem eigenen Google Drive gespeichert. Die App kann Ihre anderen Dateien nicht sehen, und es gibt keinen Basic-Bible-Server.';

  @override
  String get webSyncIntroLater => 'Sie können das jederzeit unter Einstellungen → Synchronisierung einschalten.';

  @override
  String get notNowAction => 'Nicht jetzt';

  @override
  String syncSignedInAs(Object email) {
    return 'Angemeldet als $email. Ihre Notizen werden synchronisiert.';
  }

  @override
  String get prayerBackupExport => 'Gebetsliste exportieren';

  @override
  String get prayerBackupImport => 'Gebetsliste importieren';

  @override
  String get prayerBackupHint => 'Speichern Sie Ihre Gebetsliste in einer Datei oder fügen Sie Namen aus einer Datei hinzu. Auch eine Textdatei mit einem Namen pro Zeile funktioniert.';

  @override
  String get prayerBackupSubject => 'Gebetsliste';

  @override
  String get prayerBackupExported => 'Gebetsliste exportiert.';

  @override
  String get prayerBackupEmpty => 'Ihre Gebetsliste ist leer, daher gibt es nichts zu exportieren.';

  @override
  String prayerBackupExportFailed(Object error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get prayerBackupInvalid => 'Diese Datei ist keine Gebetsliste. Verwenden Sie eine aus dieser App exportierte Datei oder eine Textdatei mit einem Namen pro Zeile.';

  @override
  String prayerBackupImportFailed(Object error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String prayerBackupImportApplied(int applied, int total) {
    return '$applied von $total Einträgen importiert.';
  }

  @override
  String prayerBackupImportNothing(int total) {
    return 'Nichts Neues: Alle $total Einträge stehen bereits auf Ihrer Liste.';
  }

  @override
  String get addToNoteAction => 'Zu Notiz hinzufügen';

  @override
  String get addToNoteTooltip => 'Zu einer vorhandenen Notiz hinzufügen';

  @override
  String get addToNoteCardAction => 'Hinzufügen';

  @override
  String get alreadyInNoteLabel => 'Bereits hinzugefügt';

  @override
  String addedToNoteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verse zur Notiz hinzugefügt.',
      one: 'Vers zur Notiz hinzugefügt.',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInNoteMessage => 'Bereits in dieser Notiz.';

  @override
  String get addToNoteEmptyMessage => 'Noch keine Notizen. Beginnen Sie eine mit „Notiz“.';

  @override
  String get addToNoteFailed => 'Konnte nicht zur Notiz hinzugefügt werden. Bitte versuche es erneut.';

  @override
  String get menuMemoryGame => 'Bibelverse lernen';

  @override
  String get syncTypeMemoryVerses => 'Merkverse';

  @override
  String get syncTypeMemoryVersesSubtitle => 'Verse, die Sie auswendig lernen, mit Schlagwörtern, Fortschritt und Serie';

  @override
  String get deleteDataMemoryVersesHint => 'Einschließlich Spielfortschritt und Serie';

  @override
  String get memorizeAction => 'Auswendig lernen';

  @override
  String memoryVerseLimit(int count) {
    return 'Ein Merkvers kann bis zu $count Verse enthalten';
  }

  @override
  String get memoryOneBookOnly => 'Wählen Sie Verse aus einem Buch zum Auswendiglernen';

  @override
  String get memoryAddTitle => 'Merkvers hinzufügen';

  @override
  String get memoryChoosePassage => 'Vers auswählen';

  @override
  String get memoryThroughVerse => 'Bis Vers';

  @override
  String get memoryWhichVerses => 'Welche Verse?';

  @override
  String get memoryTagsLabel => 'Schlagwörter';

  @override
  String get memoryTagsHint => 'Schlagwort hinzufügen, z. B. Trost oder Psalmen';

  @override
  String get memoryTextUnavailable => 'Diese Stelle ist in keiner Bibel auf diesem Gerät.';

  @override
  String get memoryAddedMessage => 'Zu den Merkversen hinzugefügt';

  @override
  String get memoryAlreadySavedMessage => 'Schon bei den Merkversen';

  @override
  String get memoryOpenAction => 'Öffnen';

  @override
  String get memoryEmptyTitle => 'Noch keine Merkverse';

  @override
  String get memoryEmptyMessage => 'Markieren Sie Verse in der Bibel und tippen Sie auf „Auswendig lernen“, oder fügen Sie hier einen hinzu.';

  @override
  String get memoryAddVerseAction => 'Vers hinzufügen';

  @override
  String get memoryPlayAction => 'Spielen';

  @override
  String get memoryAllTags => 'Alle';

  @override
  String memoryDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verse zu wiederholen',
      one: '1 Vers zu wiederholen',
      zero: 'Nichts zu wiederholen',
    );
    return '$_temp0';
  }

  @override
  String memoryNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Verse',
      one: '1 neuer Vers',
    );
    return '$_temp0';
  }

  @override
  String memoryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String memoryXpToday(int xp, int goal) {
    return '$xp / $goal XP heute';
  }

  @override
  String memoryMasteredCount(int count) {
    return '$count gelernt';
  }

  @override
  String get memoryModeMixed => 'Gemischt';

  @override
  String get memoryModeFillBlanks => 'Lücken füllen';

  @override
  String get memoryModeWordOrder => 'Wortreihenfolge';

  @override
  String get memoryModeTypeIt => 'Eintippen';

  @override
  String get memoryStatusNew => 'Neu';

  @override
  String get memoryStatusDue => 'Heute wiederholen';

  @override
  String memoryStatusDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Tagen wiederholen',
      one: 'Morgen wiederholen',
    );
    return '$_temp0';
  }

  @override
  String memoryLevelSemantics(int level, int max) {
    return 'Stufe $level von $max';
  }

  @override
  String get memoryRemovedMessage => 'Merkvers entfernt';

  @override
  String get memorySettingsTitle => 'Spieleinstellungen';

  @override
  String get memoryDailyGoalLabel => 'Tagesziel';

  @override
  String memoryXpAmount(int xp) {
    return '$xp XP';
  }

  @override
  String get memoryHeartsLabel => 'Herzen';

  @override
  String get memoryHeartsSubtitle => 'Jeder Fehler kostet ein Herz; sind alle weg, endet das Spiel';

  @override
  String get memoryNoVersesForTags => 'Keine Merkverse mit diesen Schlagwörtern';

  @override
  String get memoryPractiseVerseAction => 'Diesen Vers üben';

  @override
  String memoryPlayedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal gespielt',
      one: 'Einmal gespielt',
      zero: 'Noch nicht gespielt',
    );
    return '$_temp0';
  }

  @override
  String get memoryLearnTitle => 'Erst durchlesen';

  @override
  String get memoryLearnHint => 'Lesen Sie den Vers laut und machen Sie dann weiter.';

  @override
  String get memoryFillTitle => 'Füllen Sie die Lücken';

  @override
  String get memoryOrderTitle => 'Bringen Sie die Wörter in die richtige Reihenfolge';

  @override
  String get memoryTypeTitle => 'Tippen Sie den ersten Buchstaben jedes Wortes';

  @override
  String memoryPartOf(int index, int count) {
    return 'Teil $index von $count';
  }

  @override
  String get memoryContinue => 'Weiter';

  @override
  String get memoryPerfect => 'Perfekt!';

  @override
  String get memoryWellDone => 'Gut gemacht';

  @override
  String memoryMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String get memoryOutOfHeartsTitle => 'Keine Herzen mehr';

  @override
  String get memoryOutOfHeartsMessage => 'Lesen Sie den Vers noch einmal und versuchen Sie es dann erneut.';

  @override
  String get memoryTryAgain => 'Nochmal';

  @override
  String get memoryDone => 'Fertig';

  @override
  String get memorySessionCompleteTitle => 'Spiel geschafft!';

  @override
  String memoryXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String memoryAccuracy(int percent) {
    return '$percent % richtig';
  }

  @override
  String memoryLeveledUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verse aufgestiegen',
      one: '1 Vers aufgestiegen',
    );
    return '$_temp0';
  }

  @override
  String get memoryGoalReached => 'Tagesziel erreicht!';

  @override
  String get memoryQuitTitle => 'Spiel beenden?';

  @override
  String get memoryQuitMessage => 'Bisher verdiente XP bleiben erhalten.';

  @override
  String get memoryQuitAction => 'Beenden';

  @override
  String get memoryKeepPlaying => 'Weiterspielen';

  @override
  String memoryHeartsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Herzen übrig',
      one: '1 Herz übrig',
    );
    return '$_temp0';
  }

  @override
  String get memoryTypeFieldLabel => 'Erster Buchstabe des nächsten Wortes';

  @override
  String get memoryBlank => 'Lücke';

  @override
  String get memoryCorrect => 'Richtig';

  @override
  String get memoryNotQuite => 'Nicht ganz';

  @override
  String get memoryNothingToPlay => 'Hier gibt es noch keine Verse zum Spielen.';

  @override
  String get memoryUndo => 'Rückgängig';
}
