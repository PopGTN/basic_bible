// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get home => 'Accueil';

  @override
  String get bible => 'Bible';

  @override
  String get about => 'À propos';

  @override
  String get settings => 'Paramètres';

  @override
  String get aboutDescription => 'From Gravel Hill Bible est un lecteur de la Bible gratuit avec notes, surlignages, liste de prière, verset du jour, affichage en écran partagé et synchronisation facultative de vos notes et réglages avec Google Drive. Il est conçu et maintenu par From Gravel Hill Enterprises (https://fromgravelhill.ca/) et repose sur Basic Bible, l’application open source créée par PopGTN.';

  @override
  String get language => 'Langue';

  @override
  String get theme => 'Thème';

  @override
  String get english => 'Anglais';

  @override
  String get spanish => 'Espagnol';

  @override
  String get french => 'Français';

  @override
  String get german => 'Allemand';

  @override
  String get menu => 'Extras';

  @override
  String get readerFootnotesTooltip => 'Voir les notes de bas de page et les références';

  @override
  String get readerNotesTooltip => 'Voir les notes personnelles';

  @override
  String get savedNoteLabel => 'Note enregistrée';

  @override
  String get savedNotesLabel => 'Notes enregistrées';

  @override
  String get openAction => 'Ouvrir';

  @override
  String get editAction => 'Modifier';

  @override
  String get versionsTitle => 'Versions';

  @override
  String get searchTranslationsTooltip => 'Rechercher des traductions';

  @override
  String get importBibleFileAction => 'Importer un fichier biblique';

  @override
  String get clearTranslationCacheAction => 'Vider le cache des traductions';

  @override
  String get clearTranslationCacheTitle => 'Vider le cache des traductions ?';

  @override
  String get clearTranslationCacheDescription => 'Cela supprime du stockage local de l\'application les fichiers de traductions téléchargées, les copies de sources importées et les entrées obsolètes du registre des traductions. Les traductions intégrées resteront disponibles.';

  @override
  String get clearCacheAction => 'Vider le cache';

  @override
  String get clearedTranslationCacheMessage => 'Cache des traductions vidé.';

  @override
  String couldNotClearTranslationCache(Object error) {
    return 'Impossible de vider le cache des traductions : $error';
  }

  @override
  String get translationsFileTypeLabel => 'Fichiers bibliques';

  @override
  String unableToLoadTranslations(Object error) {
    return 'Impossible de charger les traductions : $error';
  }

  @override
  String couldNotSwitchTranslation(Object error) {
    return 'Impossible de changer de traduction : $error';
  }

  @override
  String importedTranslationMessage(Object name) {
    return '$name importée.';
  }

  @override
  String importFailedMessage(Object error) {
    return 'Échec de l\'importation : $error';
  }

  @override
  String deleteTranslationTitle(Object name) {
    return 'Supprimer $name ?';
  }

  @override
  String get deleteImportedTranslationDescription => 'Cela supprime la Bible importée de la bibliothèque et du cache de l\'application. Le fichier d\'origine sur le disque ne sera pas supprimé.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get deleteAction => 'Supprimer';

  @override
  String deletedTranslationMessage(Object name) {
    return '$name supprimée.';
  }

  @override
  String couldNotDeleteTranslation(Object error) {
    return 'Impossible de supprimer la traduction : $error';
  }

  @override
  String removeDownloadedTranslationTitle(Object name) {
    return 'Retirer le téléchargement de $name ?';
  }

  @override
  String get removeDownloadedTranslationDescription => 'Cela supprime la Bible téléchargée du stockage local de l\'application. Elle restera dans la bibliothèque comme option téléchargeable afin que vous puissiez la retélécharger plus tard.';

  @override
  String get removeAction => 'Retirer';

  @override
  String removedLocalDownloadMessage(Object name) {
    return 'Téléchargement local de $name retiré.';
  }

  @override
  String couldNotRemoveDownload(Object error) {
    return 'Impossible de retirer le téléchargement : $error';
  }

  @override
  String get moreActionsTooltip => 'Plus d\'actions';

  @override
  String get deleteImportAction => 'Supprimer l\'importation';

  @override
  String get removeDownloadAction => 'Retirer le téléchargement';

  @override
  String get availableOfflineTooltip => 'Disponible hors ligne';

  @override
  String get downloadTranslationTooltip => 'Télécharger la traduction';

  @override
  String get audioOptionsTooltip => 'Options audio';

  @override
  String get bundledTranslationSource => 'Intégrée';

  @override
  String get downloadedTranslationSource => 'Téléchargée';

  @override
  String get downloadableTranslationSource => 'Téléchargeable';

  @override
  String get importedTranslationSource => 'Importée';

  @override
  String get importBibleTitle => 'Importer une Bible';

  @override
  String unableToPrepareImport(Object error) {
    return 'Impossible de préparer l\'importation : $error';
  }

  @override
  String get translationDetailsTitle => 'Détails de la traduction';

  @override
  String get translationDetailsDescription => 'Définissez le nom, l\'abréviation, le code de langue et la description avant d\'enregistrer l\'importation.';

  @override
  String get translationNameLabel => 'Nom';

  @override
  String get translationNameHint => 'World English Bible';

  @override
  String get translationNameRequired => 'Saisissez un nom de traduction.';

  @override
  String get translationAbbreviationLabel => 'Abréviation';

  @override
  String get translationAbbreviationHint => 'WEB';

  @override
  String get translationAbbreviationHelp => 'Utilisée de la même façon que les abréviations intégrées comme KJV et ASV.';

  @override
  String get translationAbbreviationRequired => 'Saisissez une abréviation.';

  @override
  String get translationAbbreviationTaken => 'Cette abréviation est déjà utilisée.';

  @override
  String get translationLanguageCodeLabel => 'Code de langue';

  @override
  String get translationLanguageCodeHint => 'fr';

  @override
  String get translationLanguageCodeHelp => 'Utilisez un code court comme en, es, fr ou de.';

  @override
  String get translationLanguageCodeRequired => 'Saisissez un code de langue.';

  @override
  String get translationDescriptionLabel => 'Description';

  @override
  String get translationDescriptionHint => 'Importée depuis my_local_bible.xml ou my_translation.sqlite';

  @override
  String get importingAction => 'Importation...';

  @override
  String get importTranslationAction => 'Importer la traduction';

  @override
  String detectedFormatLabel(Object format) {
    return 'Format détecté : $format';
  }

  @override
  String booksFoundLabel(int count) {
    return 'Livres trouvés : $count';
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
  String get languageFilterLabel => 'Langue';

  @override
  String get allLanguagesOption => 'Toutes les langues';

  @override
  String get selectLanguageTitle => 'Sélectionner la langue';

  @override
  String get readerFontTitle => 'Police';

  @override
  String get readerFontSystemDefault => 'Par défaut du système';

  @override
  String get readerFontSectionDefault => 'Par défaut';

  @override
  String get readerFontSectionBundled => 'Incluses dans l’app';

  @override
  String get readerFontSectionImported => 'Vos polices';

  @override
  String get readerFontSectionInstalled => 'Installées sur cet appareil';

  @override
  String get readerFontImportAction => 'Importer un fichier de police';

  @override
  String get readerFontImportHint => 'Choisissez un fichier .ttf ou .otf';

  @override
  String get readerFontFileTypeLabel => 'Polices';

  @override
  String get readerFontRemoveTooltip => 'Supprimer la police';

  @override
  String readerFontRemoveTitle(Object fontName) {
    return 'Supprimer $fontName ?';
  }

  @override
  String get readerFontRemoveDescription => 'Le fichier de police importé sera supprimé de cet appareil.';

  @override
  String get readerFontSearchHint => 'Rechercher parmi les polices installées';

  @override
  String get readerFontNoInstalled => 'Aucune police installée n’a été trouvée.';

  @override
  String readerFontNoMatches(Object query) {
    return 'Aucune police ne correspond à « $query ».';
  }

  @override
  String get readerFontScanUnsupported => 'Les polices installées ne peuvent pas être listées sur cette plateforme';

  @override
  String get readerFontScanUnsupportedHint => 'Importez plutôt un fichier de police.';

  @override
  String readerFontImported(Object fontName) {
    return '$fontName importée.';
  }

  @override
  String readerFontLoadFailed(Object fontName) {
    return 'Impossible de charger $fontName.';
  }

  @override
  String get readerFontUnsupportedType => 'Seuls les fichiers de police .ttf et .otf peuvent être importés.';

  @override
  String get readerFontNotAFont => 'Ce fichier ne semble pas être une police valide.';

  @override
  String get readerFontUnloadable => 'Impossible de charger ce fichier de police.';

  @override
  String get readerFontImportFailed => 'Impossible d’importer cette police.';

  @override
  String readerFontDeleteFailed(Object fontName) {
    return 'Impossible de supprimer $fontName.';
  }

  @override
  String get readerFontPreviewSample => 'Au commencement, Dieu créa les cieux et la terre.';

  @override
  String get readerDecreaseTextSize => 'Réduire le texte';

  @override
  String get readerIncreaseTextSize => 'Agrandir le texte';

  @override
  String get readerLineSpacingTitle => 'Interligne';

  @override
  String get readerLineSpacingCompact => 'Serré';

  @override
  String get readerLineSpacingNormal => 'Normal';

  @override
  String get readerLineSpacingRelaxed => 'Aéré';

  @override
  String get readerLineSpacingLoose => 'Large';

  @override
  String get translationAboutAction => 'À propos de cette traduction';

  @override
  String get translationRightsLicenseLabel => 'Licence';

  @override
  String get translationRightsNoticeLabel => 'Mention de droits d’auteur';

  @override
  String get translationRightsPermissionsLabel => 'Autorisations';

  @override
  String get translationRightsPublicDomain => 'Domaine public';

  @override
  String get translationRightsViewLicense => 'Voir la licence';

  @override
  String get translationRightsSourceLabel => 'Source officielle';

  @override
  String get translationRightsNotesAction => 'Notes de licence complètes';

  @override
  String get translationRightsDownloadNotPermitted => 'Le titulaire des droits n’autorise pas le téléchargement de cette traduction dans l’application.';

  @override
  String get translationRightsUnknown => 'Aucune information de droits d’auteur ni de licence n’est disponible pour cette traduction.';

  @override
  String get translationRightsUnknownImported => 'Vous avez importé cette traduction depuis un fichier ; l’application n’a donc aucune information de droits d’auteur ni de licence. Assurez-vous d’avoir le droit de l’utiliser.';

  @override
  String get searchBibleHint => 'Rechercher dans la Bible';

  @override
  String get clearAction => 'Effacer';

  @override
  String get searchTypePrompt => 'Saisissez un mot ou une expression à rechercher.';

  @override
  String searchFailed(Object error) {
    return 'La recherche a échoué : $error';
  }

  @override
  String get searchNoResults => 'Aucun verset trouvé.';

  @override
  String searchResultsCapped(int limit) {
    return 'Affichage des $limit premiers versets. Ajoutez des mots pour affiner la recherche.';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets',
      one: '1 verset',
    );
    return '$_temp0';
  }

  @override
  String get searchScopeAll => 'Toute la Bible';

  @override
  String get searchScopeOldTestament => 'Ancien Testament';

  @override
  String get searchScopeNewTestament => 'Nouveau Testament';

  @override
  String get searchScopeCurrentBook => 'Ce livre';

  @override
  String get searchScopeCurrentChapter => 'Ce chapitre';

  @override
  String get splitViewTooltip => 'Vue partagée';

  @override
  String get closeSplitViewTooltip => 'Fermer la vue partagée';

  @override
  String get paneTranslationTooltip => 'Traduction pour ce panneau';

  @override
  String couldNotLoadTranslation(Object error) {
    return 'Impossible de charger cette traduction : $error';
  }

  @override
  String get chapterNotFound => 'Chapitre introuvable';

  @override
  String get noteDateFieldModified => 'Dernière modification';

  @override
  String get noteDateFieldCreated => 'Création';

  @override
  String get noteDateRangeAny => 'N\'importe quand';

  @override
  String get noteDateRangeToday => 'Aujourd\'hui';

  @override
  String get noteDateRangePastWeek => 'Semaine passée';

  @override
  String get noteDateRangePastMonth => 'Mois passé';

  @override
  String get noteDateRangePastYear => 'Année passée';

  @override
  String get noteTypeNote => 'Note';

  @override
  String get noteTypeHighlightOnly => 'Surlignage uniquement';

  @override
  String get notesDateButton => 'Date';

  @override
  String get notesDateButtonCreated => 'Date : création';

  @override
  String notesDateCreatedRange(Object range) {
    return 'Création : $range';
  }

  @override
  String get notesDateShowSection => 'Afficher';

  @override
  String get notesDateSortSection => 'Par date (plus récentes d\'abord)';

  @override
  String get linkedVersesTitle => 'Versets liés';

  @override
  String get showLessAction => 'Afficher moins';

  @override
  String showAllCountAction(int count) {
    return 'Tout afficher (+$count)';
  }

  @override
  String get readFrontMatterAction => 'Lire';

  @override
  String get boldWordsOfJesusTitle => 'Paroles de Jésus en gras';

  @override
  String get boldWordsOfJesusSubtitle => 'Affiche les paroles de Jésus en gras en plus du rouge. Désactivé par défaut, comme dans la plupart des Bibles à lettres rouges.';

  @override
  String get openSourceLicensesTitle => 'Licences open source';

  @override
  String get openSourceLicensesSubtitle => 'Bibliothèques et code utilisés par cette application';

  @override
  String get exportTranslationHelp => 'Exporte le fichier SQLite d\'une traduction enregistrée sur cet appareil. Téléchargez une traduction depuis Traductions pour l\'exporter.';

  @override
  String get noDownloadedTranslationsToExport => 'Aucune traduction téléchargée à exporter.';

  @override
  String get downloadNotificationChannelName => 'Téléchargements de la Bible';

  @override
  String get downloadNotificationChannelDescription => 'Progression des téléchargements de traductions de la Bible';

  @override
  String get downloadNotificationStarting => 'Démarrage…';

  @override
  String get downloadNotificationInstalling => 'Installation…';

  @override
  String downloadNotificationProgressTitle(Object name) {
    return 'Téléchargement de $name';
  }

  @override
  String downloadNotificationDoneTitle(Object name) {
    return '$name téléchargée';
  }

  @override
  String get downloadNotificationDoneBody => 'Prête à être lue hors ligne.';

  @override
  String get downloadNotificationFailedTitle => 'Échec du téléchargement';

  @override
  String downloadNotificationFailedBody(Object name) {
    return 'Impossible de télécharger $name.';
  }

  @override
  String get playAudioTooltip => 'Lire l’audio';

  @override
  String get splitFollowMainTitle => 'Ouvrir la vue partagée au chapitre actuel';

  @override
  String get splitFollowMainSubtitle => 'À chaque ouverture de la vue partagée, le second panneau commence au chapitre du lecteur principal. Désactivé par défaut : le panneau reste où vous l’avez laissé jusqu’au redémarrage de l’app.';

  @override
  String get searchTooltip => 'Rechercher';

  @override
  String get readerOptionsTooltip => 'Options de lecture';

  @override
  String get relatedContentAction => 'Contenu associé';

  @override
  String get fontsAndSettingsAction => 'Polices et paramètres';

  @override
  String get continuousScrollingTitle => 'Défilement continu';

  @override
  String get documentModeTitle => 'Mode document';

  @override
  String get showNotesAcrossTranslationsTitle => 'Afficher les notes dans les autres traductions';

  @override
  String get allSettingsAction => 'Tous les paramètres';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get addNoteAction => 'Ajouter une note';

  @override
  String get viewAction => 'Voir';

  @override
  String get crossReferencesTitle => 'Références croisées';

  @override
  String get noCrossReferences => 'Aucune référence croisée pour ce verset.';

  @override
  String couldNotParseReference(Object label) {
    return 'Impossible de lire la référence : $label';
  }

  @override
  String get currentTranslationLabel => 'Traduction actuelle';

  @override
  String get backToDetailsAction => 'Retour aux détails';

  @override
  String get backToNoteAction => 'Retour à la note';

  @override
  String readerErrorMessage(Object error) {
    return 'Erreur : $error';
  }

  @override
  String failedToLoadBible(Object error) {
    return 'Impossible de charger la Bible : $error';
  }

  @override
  String get shareTextCopied => 'Copié, avec un lien vers ces versets.';

  @override
  String get highlightAction => 'Surligner';

  @override
  String get noteAction => 'Note';

  @override
  String get copyAction => 'Copier';

  @override
  String get shareAction => 'Partager';

  @override
  String get noteHighlightsEditedFromNote => 'Les surlignages de note se modifient depuis la note elle-même.';

  @override
  String get previewUnavailable => 'Aperçu indisponible pour cette référence.';

  @override
  String get openInBibleAction => 'Ouvrir dans la Bible';

  @override
  String get previousChapterTooltip => 'Chapitre précédent';

  @override
  String get nextChapterTooltip => 'Chapitre suivant';

  @override
  String get sourceDetailsTitle => 'Détails de la source';

  @override
  String get quoteSpeakerLabel => 'Locuteur de la citation';

  @override
  String get lemmaLabel => 'Lemme';

  @override
  String get morphologyLabel => 'Morphologie';

  @override
  String get translationNotAvailable => 'Traduction indisponible.';

  @override
  String get currentTranslationNotAvailable => 'La traduction actuelle est indisponible.';

  @override
  String get saveNoteFailed => 'Impossible d’enregistrer la note. Veuillez réessayer.';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get noteFieldLabel => 'Note';

  @override
  String get noteFieldHint => 'Écrivez votre note ici.';

  @override
  String get primaryVerseTitle => 'Verset principal';

  @override
  String get removeVerseTitle => 'Retirer le verset ?';

  @override
  String get addVerseAction => 'Ajouter un verset';

  @override
  String get connectedHighlightTitle => 'Surlignage associé';

  @override
  String get noneOption => 'Aucun';

  @override
  String get connectedHighlightDescription => 'Cette note conservera un surlignage associé sur son verset principal.';

  @override
  String get labelsFieldLabel => 'Étiquettes';

  @override
  String get labelsFieldHint => 'Ajouter une étiquette';

  @override
  String get onlyStandaloneHighlightsRemovable => 'Seuls les surlignages indépendants peuvent être retirés ici. Modifiez une note pour changer son surlignage.';

  @override
  String noteVerseLimit(int count) {
    return 'Une note peut être liée à $count versets au maximum. Veuillez sélectionner une plage plus petite.';
  }

  @override
  String get deleteAnnotationTitle => 'Supprimer ?';

  @override
  String get deleteAnnotationDescription => 'Cette note ou ce surlignage sera définitivement supprimé.';

  @override
  String get noReferenceHistory => 'Aucun historique de références pour l’instant.';

  @override
  String get recentReferencesTitle => 'Références récentes';

  @override
  String get referencesTitle => 'Références';

  @override
  String get historyTooltip => 'Historique';

  @override
  String get searchBooksHint => 'Rechercher des livres';

  @override
  String get chaptersLabel => 'Chapitres';

  @override
  String goToReference(Object reference) {
    return 'Aller à $reference';
  }

  @override
  String versesInChapter(Object chapter) {
    return 'Versets du chapitre $chapter';
  }

  @override
  String get keepOneTranslationMessage => 'Au moins une traduction doit rester sur cet appareil. Téléchargez ou importez-en une autre avant de retirer celle-ci.';

  @override
  String get hymnsTab => 'Cantiques';

  @override
  String get hymnSearchHint => 'Numéro, titre, paroles ou auteur';

  @override
  String get hymnSortTooltip => 'Trier';

  @override
  String get hymnSortNumber => 'Par numéro';

  @override
  String get hymnSortAlphabetical => 'Alphabétique';

  @override
  String get hymnFavoritesOnly => 'Afficher les favoris';

  @override
  String get hymnShowAll => 'Afficher tous les cantiques';

  @override
  String get hymnCountLabel => 'Cantiques';

  @override
  String get hymnNoResults => 'Aucun cantique ne correspond à votre recherche.';

  @override
  String get hymnNoFavorites => 'Aucun favori pour l\'instant. Touchez l\'étoile d\'un cantique pour l\'ajouter.';

  @override
  String get hymnPickHint => 'Choisissez un cantique pour le lire ici.';

  @override
  String get hymnalLoadError => 'Impossible d\'ouvrir ce recueil.';

  @override
  String get hymnChorusLabel => 'Refrain';

  @override
  String get hymnOptionalChorus => 'Refrain facultatif';

  @override
  String get hymnOptionalVerse => 'Strophe facultative';

  @override
  String get hymnAddFavorite => 'Ajouter aux favoris';

  @override
  String get hymnRemoveFavorite => 'Retirer des favoris';

  @override
  String get hymnCopied => 'Cantique copié';

  @override
  String get hymnPrint => 'Imprimer';

  @override
  String get hymnPrevious => 'Cantique précédent';

  @override
  String get hymnNext => 'Cantique suivant';

  @override
  String get hymnDisplaySettings => 'Affichage';

  @override
  String get hymnTextSize => 'Taille du texte';

  @override
  String get hymnChorusEveryVerse => 'Afficher le refrain après chaque strophe';

  @override
  String get hymnChorusEveryVerseSubtitle => 'Désactivé, le refrain apparaît une fois après la strophe 1, comme dans le livre imprimé.';

  @override
  String get hymnShowDetails => 'Afficher auteur, mètre et mélodie';

  @override
  String get hymnShowOptional => 'Afficher les strophes et refrains facultatifs';

  @override
  String get hymnAboutBook => 'À propos de ce recueil';

  @override
  String get hymnReportConcern => 'Signaler un problème de droits d\'auteur';

  @override
  String get hymnReportUnavailable => 'Impossible d\'ouvrir la page de signalement. Réessayez plus tard.';

  @override
  String get hymnalPublisher => 'Éditeur';

  @override
  String get hymnalEdition => 'Édition';

  @override
  String get hymnalIsbn => 'ISBN';

  @override
  String get hymnalCopyright => 'Droits d\'auteur';

  @override
  String get hymnalPermission => 'Autorisation';

  @override
  String get hymnalSource => 'Source';

  @override
  String get hymnalSourceBundled => 'Inclus dans l\'application';

  @override
  String get hymnalSourceImported => 'Importé depuis un fichier de cet appareil';

  @override
  String hymnalSourceRepository(String source) {
    return 'Téléchargé depuis $source';
  }

  @override
  String get hymnalSourceBundledShort => 'Inclus';

  @override
  String get hymnalSourceImportedShort => 'Importé';

  @override
  String get hymnalSourceRepositoryShort => 'Téléchargé';

  @override
  String get hymnalThirdPartyNotice => 'Ce recueil n\'est pas fourni avec l\'application. Ses droits relèvent de la personne qui l\'a fourni.';

  @override
  String get hymnalLibraryTitle => 'Recueils';

  @override
  String get hymnalManageBooks => 'Gérer les recueils';

  @override
  String get hymnalInstalledSection => 'Sur cet appareil';

  @override
  String get hymnalAvailableSection => 'Disponibles dans les dépôts';

  @override
  String get hymnalImportFile => 'Importer un fichier de recueil';

  @override
  String get hymnalImportSubtitle => 'Fichiers JSON de recueil (.json ou .json.gz)';

  @override
  String hymnalImported(String title) {
    return '« $title » ajouté';
  }

  @override
  String hymnalImportFailed(String error) {
    return 'Import impossible : $error';
  }

  @override
  String get hymnalOpenBook => 'Ouvrir';

  @override
  String hymnalDeleteTitle(String title) {
    return 'Retirer « $title » ?';
  }

  @override
  String get hymnalDeleteMessage => 'Le recueil est retiré de cet appareil. Vos favoris sont conservés si vous l\'ajoutez à nouveau.';

  @override
  String get hymnalNoRepoBooks => 'Vos dépôts ne proposent encore aucun recueil.';

  @override
  String get hymnalDownload => 'Télécharger';

  @override
  String get hymnalDownloaded => 'Installé';

  @override
  String get hymnalNotDownloadable => 'Listé seulement — non proposé au téléchargement';

  @override
  String hymnalDownloadFailed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get manageRepositories => 'Gérer les dépôts';

  @override
  String get manageRepositoriesSubtitle => 'D\'où les recueils peuvent être téléchargés';

  @override
  String get repositoriesTitle => 'Dépôts';

  @override
  String get repositoriesIntro => 'Les dépôts listent les recueils téléchargeables. Le dépôt officiel est géré par les développeurs de l\'application ; les autres par des tiers.';

  @override
  String get repositoryOfficial => 'Officiel';

  @override
  String get repositoryAdd => 'Ajouter un dépôt';

  @override
  String get repositoryUrlLabel => 'Adresse du dépôt (https://…)';

  @override
  String get repositoryCheck => 'Vérifier';

  @override
  String repositoryAdded(String name) {
    return '« $name » ajouté';
  }

  @override
  String repositoryAddFailed(String error) {
    return 'Impossible d\'ajouter le dépôt : $error';
  }

  @override
  String get repositoryRefresh => 'Actualiser';

  @override
  String get repositoryRemove => 'Retirer';

  @override
  String repositoryRemoveTitle(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String get repositoryRemoveMessage => 'Les recueils téléchargés depuis ce dépôt seront aussi retirés de cet appareil.';

  @override
  String get repositoryLoadFailed => 'Impossible de charger ce dépôt pour le moment.';

  @override
  String repositoryMaintainer(String name) {
    return 'Géré par $name';
  }

  @override
  String get repositoryOwnerNote => 'Du propriétaire du dépôt :';

  @override
  String get repositoryDisclaimerTitle => 'Dépôt tiers';

  @override
  String get repositoryDisclaimerBody => 'Ce dépôt est géré par un tiers, et non par les développeurs de l\'application. Nous n\'hébergeons, ne vérifions ni ne distribuons son contenu, et ne pouvons pas confirmer que son propriétaire a le droit de le partager. Vous êtes responsable de vos téléchargements. Pour signaler un problème de droits d\'auteur, utilisez « Signaler un problème de droits d\'auteur » dans la page « À propos » du recueil, qui contacte le propriétaire du dépôt.';

  @override
  String get repositoryDisclaimerAccept => 'Je comprends que ce contenu n\'est pas fourni par l\'application';

  @override
  String get legalTitle => 'Mentions légales et demandes de retrait';

  @override
  String get legalSubtitle => 'Droits du contenu, sources tierces et demandes de retrait';

  @override
  String get legalBundledHeading => 'Contenu inclus dans l\'application';

  @override
  String get legalBundledBody => 'Les recueils inclus dans l\'application sont distribués avec l\'autorisation de leurs éditeurs. Les mentions de droits et d\'autorisation figurent dans la page « À propos » de chaque recueil et accompagnent chaque cantique copié, partagé ou imprimé.';

  @override
  String get legalThirdPartyHeading => 'Dépôts tiers';

  @override
  String get legalThirdPartyBody => 'Les dépôts que vous ajoutez vous-même sont gérés par d\'autres personnes. Leur contenu n\'est ni hébergé, ni vérifié, ni distribué par les développeurs de l\'application, et nous ne garantissons pas que leurs propriétaires aient le droit de le partager. Les demandes concernant ce contenu doivent être adressées au propriétaire du dépôt, dont le contact figure dans la page « À propos » de chaque recueil.';

  @override
  String get legalImportedHeading => 'Fichiers importés';

  @override
  String get legalImportedBody => 'Les fichiers importés restent sur votre appareil et ne sont jamais partagés par l\'application. N\'importez que des fichiers que vous avez le droit d\'utiliser.';

  @override
  String get legalTakedownHeading => 'Demandes de retrait';

  @override
  String get legalTakedownBody => 'Si vous détenez les droits d\'un contenu inclus dans l\'application ou listé dans le dépôt officiel et souhaitez son retrait, envoyez une demande de retrait. Indiquez le recueil et les numéros de cantiques, l\'œuvre concernée et comment vous joindre. Une fois la demande confirmée, le contenu est retiré du dépôt officiel et les recueils retirés sont supprimés des appareils lors de la prochaine actualisation des dépôts.';

  @override
  String get legalReportButton => 'Envoyer une demande de retrait';

  @override
  String hymnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cantiques',
      one: '1 cantique',
    );
    return '$_temp0';
  }

  @override
  String get repositoryGuide => 'Fonctionnement des dépôts et comment créer le vôtre';

  @override
  String get hymnalNameTitle => 'Nommer ce recueil';

  @override
  String get hymnalNameLabel => 'Nom';

  @override
  String get hymnalNameRequired => 'Saisissez un nom';

  @override
  String get hymnalShortNameLabel => 'Nom court (facultatif)';

  @override
  String get hymnalShortNameHelper => 'Affiché en haut de l\'onglet Cantiques, par ex. BHB';

  @override
  String get hymnalImportAction => 'Importer';

  @override
  String hymnalImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cantiques trouvés.',
      one: '1 cantique trouvé.',
    );
    return '$_temp0';
  }

  @override
  String get hymnalImportReplaces => 'Ce recueil est déjà sur l\'appareil. L\'importer le remplace ; vos favoris sont conservés.';

  @override
  String get hymnalRename => 'Renommer';

  @override
  String get hymnalRenameAction => 'Enregistrer';

  @override
  String get hymnalImportGuide => 'Comment importer';

  @override
  String get hymnalMakeGuide => 'Créer votre propre fichier de recueil';

  @override
  String get linkOpenFailed => 'Impossible d\'ouvrir le lien.';

  @override
  String get reportChooseRoute => 'Comment souhaitez-vous l\'envoyer ?';

  @override
  String reportByEmail(String email) {
    return 'E-mail à $email';
  }

  @override
  String get reportByEmailSubtitle => 'Privé. Ouvre votre application de messagerie.';

  @override
  String get reportByGitHub => 'Ouvrir un ticket GitHub';

  @override
  String get reportByGitHubSubtitle => 'Public : tout le monde peut le lire. Nécessite un compte GitHub.';

  @override
  String reportNoEmailApp(String email) {
    return 'Aucune application de messagerie ne s\'est ouverte. Écrivez à $email.';
  }

  @override
  String get hymnTextSmaller => 'Texte plus petit';

  @override
  String get hymnTextLarger => 'Texte plus grand';

  @override
  String get hymnOpenOnNumber => 'Ouvrir un cantique en tapant son numéro';

  @override
  String get hymnOpenOnNumberSubtitle => 'Taper 122 dans la recherche ouvre le cantique 122. Si des numéros plus longs commencent pareil (12 → 120–129), il s\'ouvre après une courte pause.';

  @override
  String get settingsAppStartup => 'Démarrage de l\'application';

  @override
  String get settingsOpenBibleTabTitle => 'Ouvrir l\'onglet Bible par défaut';

  @override
  String get settingsOpenBibleTabSubtitle => 'Démarrer sur la page Bible plutôt que sur l\'onglet Accueil à l\'ouverture de l\'application.';

  @override
  String get settingsBibleViewerSection => 'Lecteur de la Bible';

  @override
  String get settingsShowIntroductionsTitle => 'Afficher les introductions';

  @override
  String get settingsShowIntroductionsSubtitle => 'Afficher les introductions des livres et les pages liminaires lorsqu\'elles existent.';

  @override
  String get settingsBoldDivineNameTitle => 'Nom divin en gras (SEIGNEUR)';

  @override
  String get settingsBoldDivineNameSubtitle => 'Afficher le nom divin (SEIGNEUR / Yahweh) en gras. Désactivé par défaut — à activer si votre traduction le signale.';

  @override
  String get settingsUnderlineProperNamesTitle => 'Souligner les noms propres';

  @override
  String get settingsUnderlineProperNamesSubtitle => 'Souligner les noms propres lorsque la source les signale.';

  @override
  String get settingsHighlightStrongsTitle => 'Surligner les mots Strong';

  @override
  String get settingsHighlightStrongsSubtitle => 'Souligner et colorer les mots que la source relie à des numéros de Strong ou à d\'autres étiquettes de mots. Désactivé par défaut.';

  @override
  String get settingsBracketAdditionsTitle => 'Mettre les ajouts des traducteurs entre crochets';

  @override
  String get settingsBracketAdditionsSubtitle => 'Afficher les mots ajoutés par les traducteurs entre [crochets]. Désactivez cette option si vous préférez l\'italique seul.';

  @override
  String get settingsSourceBoldTitle => 'Utiliser le gras de la source';

  @override
  String get settingsSourceBoldSubtitle => 'Respecter l\'emphase en gras du format source pour les balises comme les mots-clés et les passages explicitement en gras.';

  @override
  String get settingsSourceDetailsTitle => 'Afficher les détails de la source';

  @override
  String get settingsSourceDetailsSubtitle => 'Afficher dans la fiche du verset les données d\'étude comme les numéros de Strong, les lemmes, la morphologie et les locuteurs des citations. Désactivé par défaut.';

  @override
  String get settingsVerseSelectorTitle => 'Activer le sélecteur de versets';

  @override
  String get settingsVerseSelectorSubtitle => 'Permettre au sélecteur de références d\'aller jusqu\'au choix du verset, et pas seulement du chapitre. Désactivé par défaut.';

  @override
  String get settingsNotesSection => 'Notes';

  @override
  String get settingsConfirmUnlinkTitle => 'Confirmer avant de retirer des versets liés';

  @override
  String get settingsConfirmUnlinkSubtitle => 'Afficher une boîte de dialogue de confirmation avant de détacher un verset d\'une note.';

  @override
  String get showNotesAcrossTranslationsSubtitle => 'Afficher les notes et surlignages d\'un verset même s\'ils ont été enregistrés dans une autre traduction. Désactivé par défaut.';

  @override
  String get settingsAdvancedTitle => 'Avancé';

  @override
  String get settingsAdvancedSubtitle => 'Outils de développement — exporter les bases de données des traductions';

  @override
  String get advancedWarning => 'Ces outils sont destinés au développement et au débogage. Les fichiers de base de données exportés contiennent le contenu analysé de la Bible — vérifiez que vous avez le droit de redistribuer une traduction avant de la partager.';

  @override
  String get advancedCatalogUrlSaved => 'URL du catalogue des traductions enregistrée.';

  @override
  String get advancedCatalogUrlReset => 'URL du catalogue des traductions rétablie par défaut.';

  @override
  String advancedCouldNotSaveCatalog(Object error) {
    return 'Impossible d\'enregistrer l\'URL du catalogue : $error';
  }

  @override
  String advancedCouldNotResetCatalog(Object error) {
    return 'Impossible de réinitialiser l\'URL du catalogue : $error';
  }

  @override
  String get advancedExportHeading => 'Exporter les bases de données des traductions';

  @override
  String get advancedWebExportNotice => 'Les versions pour navigateur peuvent lire et mettre en cache des traductions, mais l\'export des fichiers de base de données en cache n\'est pas encore disponible sur le web.';

  @override
  String advancedFailedToLoadTranslations(Object error) {
    return 'Échec du chargement des traductions : $error';
  }

  @override
  String get advancedCatalogTitle => 'URL du catalogue des traductions';

  @override
  String get advancedCatalogDescription => 'Remplacez le catalogue JSON distant utilisé pour charger les traductions disponibles. Laissez vide ou touchez Réinitialiser pour revenir à la source par défaut intégrée.';

  @override
  String get advancedCatalogUrlLabel => 'URL du catalogue';

  @override
  String get advancedCatalogUsingDefault => 'Utilisation du point d\'accès au catalogue par défaut intégré.';

  @override
  String get advancedCatalogUsingCustom => 'Utilisation d\'un point d\'accès au catalogue personnalisé.';

  @override
  String advancedCatalogDefaultLabel(Object url) {
    return 'Par défaut : $url';
  }

  @override
  String get advancedResetToDefault => 'Rétablir par défaut';

  @override
  String get advancedCatalogUrlInvalid => 'Saisissez une URL complète, par exemple https://example.com/catalog.json';

  @override
  String get advancedCatalogUrlNeedsHttps => 'Les URL de catalogue doivent utiliser https:// (http:// n\'est autorisé que pour localhost).';

  @override
  String advancedExportCompleted(Object name) {
    return 'Export terminé pour $name.';
  }

  @override
  String advancedExportFailed(Object error) {
    return 'Échec de l\'export : $error';
  }

  @override
  String get exportAction => 'Exporter';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String get syncUnavailableOnWeb => 'La synchronisation Google n\'est pas disponible dans le navigateur';

  @override
  String get syncUnavailableOnWebHint => 'Utilisez l\'application mobile ou de bureau pour synchroniser les notes.';

  @override
  String get syncNotConfigured => 'La synchronisation Google n\'est pas configurée pour cette version';

  @override
  String get syncNotConfiguredHint => 'Les identifiants client OAuth sont manquants — voir docs/google_sync_setup.md.';

  @override
  String get syncSignInTitle => 'Se connecter avec Google';

  @override
  String get syncSignInSubtitle => 'Sauvegardez vos notes, surlignages, liste de prière et paramètres sur votre propre Google Drive et synchronisez-les, avec votre position de lecture, entre vos appareils.';

  @override
  String get syncModeTitle => 'Mode de synchronisation';

  @override
  String get syncModeDescription => 'Le mode automatique synchronise après chaque modification de vos notes, de votre liste de prière ou de vos paramètres, à l\'ouverture de l\'application et quand vous la quittez. Le mode manuel ne synchronise que lorsque vous touchez Synchroniser maintenant.';

  @override
  String syncContinueReading(Object place) {
    return 'Continuer la lecture de $place depuis votre autre appareil ?';
  }

  @override
  String get syncContinueReadingAction => 'Ouvrir';

  @override
  String get syncModeAutomatic => 'Automatique';

  @override
  String get syncModeManual => 'Manuel';

  @override
  String get syncSyncing => 'Synchronisation…';

  @override
  String get syncNotSyncedYet => 'Pas encore synchronisé';

  @override
  String syncLastSynced(Object when) {
    return 'Dernière synchronisation : $when';
  }

  @override
  String get syncJustNow => 'à l\'instant';

  @override
  String syncMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String syncHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String get syncChooseTitle => 'Choisir les éléments à synchroniser';

  @override
  String get syncChooseEverything => 'Tout';

  @override
  String syncChooseSome(int count, int total) {
    return '$count éléments sur $total';
  }

  @override
  String get syncChooseNothing => 'Rien';

  @override
  String get syncEverythingTitle => 'Tout synchroniser';

  @override
  String get syncEverythingSubtitle => 'Inclut aussi ce que les futures versions synchroniseront.';

  @override
  String get syncTypeNotes => 'Notes et surlignages';

  @override
  String get syncTypeNotesSubtitle => 'Vos notes, surlignages et les versets associés';

  @override
  String get syncTypePrayerList => 'Liste de prières';

  @override
  String get syncTypePrayerListSubtitle => 'Noms et sujets de votre liste de prières';

  @override
  String get syncTypeSettings => 'Paramètres';

  @override
  String get syncTypeSettingsSubtitle => 'Thème, langue et affichage du texte biblique';

  @override
  String get syncTypeReadingPosition => 'Position de lecture';

  @override
  String get syncTypeReadingPositionSubtitle => 'Propose de reprendre là où vous vous êtes arrêté sur un autre appareil';

  @override
  String get syncChooseFooter => 'Ces choix ne s\'appliquent qu\'à cet appareil. Désactiver un élément arrête sa synchronisation ici ; la copie dans votre Google Drive est conservée et vos modifications entre-temps sont synchronisées quand vous le réactivez.';

  @override
  String get syncTypeHymnFavorites => 'Cantiques favoris';

  @override
  String get syncTypeHymnFavoritesSubtitle => 'Les cantiques que vous avez marqués d\'une étoile, dans tous les recueils';

  @override
  String get syncTypeHymnBooks => 'Recueils de cantiques';

  @override
  String get syncTypeHymnBooksSubtitle => 'Les recueils que vous avez. Ceux d\'un dépôt sont proposés au téléchargement sur vos autres appareils';

  @override
  String get syncTypeImportedHymnBooks => 'Fichiers de recueils importés';

  @override
  String get syncTypeImportedHymnBooksSubtitle => 'Copie aussi dans votre Google Drive les recueils importés depuis un fichier, pour que vos autres appareils puissent les télécharger. Ne synchronisez que des recueils que vous avez le droit de copier.';

  @override
  String get deleteDataTitle => 'Supprimer vos données';

  @override
  String get deleteDataEntrySubtitle => 'Retirer les notes, listes et autres données de cet appareil ou de votre Google Drive';

  @override
  String get deleteDataWhat => 'Quoi supprimer';

  @override
  String get deleteDataWhere => 'Où';

  @override
  String get deleteDataHymnBooksHint => 'Recueils téléchargés et importés, et leurs fichiers synchronisés. Les recueils intégrés restent.';

  @override
  String get deleteDataSettingsHint => 'Sur cet appareil, les paramètres reviennent à leurs valeurs par défaut.';

  @override
  String get deleteDataOnDevice => 'Cet appareil';

  @override
  String get deleteDataOnDrive => 'Google Drive';

  @override
  String get deleteDataBoth => 'Les deux';

  @override
  String get deleteDataOnDeviceHint => 'La copie dans votre Google Drive est conservée. La synchronisation de ces éléments s\'arrête sur cet appareil ; sinon, la prochaine synchronisation les ramènerait.';

  @override
  String get deleteDataOnDriveHint => 'Cet appareil garde ses données. La synchronisation de ces éléments s\'arrête sur cet appareil ; sinon, la prochaine synchronisation les renverrait.';

  @override
  String get deleteDataBothHint => 'Supprimé ici et dans votre Google Drive. Les autres appareils qui synchronisent encore ces éléments renverront leur propre copie ; supprimez-les aussi là-bas ou désactivez leur synchronisation.';

  @override
  String get deleteDataSignedOutHint => 'Vous n\'êtes pas connecté : seules les données de cet appareil peuvent être supprimées.';

  @override
  String get deleteDataAction => 'Supprimer';

  @override
  String get deleteDataConfirmTitle => 'Supprimer ces données ?';

  @override
  String deleteDataConfirmBody(String items, String place) {
    return '$items sera supprimé de : $place. Cette action est irréversible.';
  }

  @override
  String get deleteDataDone => 'Supprimé.';

  @override
  String deleteDataFailed(String error) {
    return 'Impossible de tout supprimer : $error';
  }

  @override
  String get hymnalFromOtherDevicesSection => 'De vos autres appareils';

  @override
  String get hymnalImportedOnOtherDevice => 'Importé sur un autre appareil';

  @override
  String get hymnalRemoveFromList => 'Retirer de la liste';

  @override
  String get syncNowAction => 'Synchroniser maintenant';

  @override
  String get signOutAction => 'Se déconnecter';

  @override
  String get noteStorageTitle => 'Stockage des notes';

  @override
  String get noteStorageCalculating => 'Calcul de la taille de la base de notes locale…';

  @override
  String noteStorageCounts(int active, int deleted) {
    return '$active actives • $deleted marques de suppression';
  }

  @override
  String get purgeDeletedNotesTitle => 'Supprimer les anciennes notes effacées';

  @override
  String get purgeDeletedNotesSubtitle => 'Supprime les marques de suppression de plus de 30 jours afin de garder le stockage propre sans effacer les notes actives.';

  @override
  String get resetNotesTitle => 'Réinitialiser toutes les notes enregistrées';

  @override
  String get resetNotesSubtitle => 'Efface toutes les notes et tous les surlignages de cet appareil.';

  @override
  String get exportNotesTitle => 'Exporter les notes';

  @override
  String get exportNotesSubtitle => 'Enregistrez toutes les notes et tous les surlignages dans un fichier de sauvegarde SQLite.';

  @override
  String get importNotesTitle => 'Importer des notes';

  @override
  String get importNotesSubtitle => 'Fusionnez les notes d\'un fichier de sauvegarde. N\'écrase jamais les modifications locales plus récentes.';

  @override
  String get notAvailableInBrowser => 'Non disponible dans le navigateur.';

  @override
  String get notesExportedMessage => 'Notes exportées.';

  @override
  String notesExportFailedMessage(Object error) {
    return 'Échec de l\'export : $error';
  }

  @override
  String notesImportAllUpToDate(int total) {
    return 'Import terminé — les $total notes étaient déjà à jour.';
  }

  @override
  String notesImportApplied(int applied, int total) {
    return '$applied notes sur $total importées.';
  }

  @override
  String notesImportAppliedWithUpToDate(int applied, int total, int upToDate) {
    return '$applied notes sur $total importées ($upToDate déjà à jour).';
  }

  @override
  String notesCleanupRemoved(int count) {
    return '$count anciennes notes effacées supprimées.';
  }

  @override
  String get notesCleanupNothing => 'Aucune ancienne note effacée à nettoyer pour l\'instant.';

  @override
  String notesCleanupFailed(Object error) {
    return 'Échec du nettoyage : $error';
  }

  @override
  String get notesResetDialogTitle => 'Réinitialiser toutes les notes ?';

  @override
  String get notesResetDialogSignedIn => 'Cela supprime toutes les notes et tous les surlignages enregistrés de cet appareil uniquement. Les notes synchronisées avec Google Drive seront téléchargées à nouveau lors de la prochaine synchronisation — déconnectez-vous d\'abord pour garder cet appareil vide.';

  @override
  String get notesResetDialogLocal => 'Cela supprime définitivement toutes les notes et tous les surlignages enregistrés sur cet appareil.';

  @override
  String get deleteAllAction => 'Tout supprimer';

  @override
  String get notesAllDeletedMessage => 'Toutes les notes ont été supprimées de cet appareil.';

  @override
  String notesResetFailed(Object error) {
    return 'Échec de la réinitialisation : $error';
  }

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSoft => 'Doux';

  @override
  String get themeBlack => 'Noir';

  @override
  String get themeWhite => 'Blanc';

  @override
  String get themeBlue => 'Bleu';

  @override
  String get themeRed => 'Rouge';

  @override
  String get bibleLoadErrorParse => 'Une erreur s\'est produite lors de l\'analyse du fichier de la Bible. Essayez une autre traduction ou contactez l\'assistance.';

  @override
  String get bibleLoadErrorOpenForSession => 'Une erreur s\'est produite lors de l\'ouverture du fichier de la Bible pour cette session.';

  @override
  String get bibleLoadErrorImport => 'Une erreur s\'est produite lors de l\'importation du fichier de la Bible. Vérifiez que le fichier sélectionné est une Bible XML valide ou une base de données de traduction SQLite exportée.';

  @override
  String get bibleLoadErrorLoad => 'Une erreur s\'est produite lors du chargement de la Bible. Essayez une autre traduction ou contactez l\'assistance.';

  @override
  String get readerSortAlphabeticallyTooltip => 'Trier par ordre alphabétique';

  @override
  String get readerSortCanonicalTooltip => 'Afficher l\'ordre canonique';

  @override
  String get pickChapterPrompt => 'Choisissez un chapitre.';

  @override
  String get pickChapterOrVersePrompt => 'Choisissez un chapitre et, si vous le souhaitez, un verset.';

  @override
  String savedAnnotationsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Annotations enregistrées',
      one: 'Annotation enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get savedHighlightLabel => 'Surlignage enregistré';

  @override
  String versesSelectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets sélectionnés',
      one: '1 verset sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get savedNoteBadge => 'note enregistrée';

  @override
  String get savedHighlightBadge => 'surlignage enregistré';

  @override
  String get verseCopiedMessage => 'Verset copié.';

  @override
  String highlightSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Surlignages enregistrés pour $count versets.',
      one: 'Surlignage enregistré.',
    );
    return '$_temp0';
  }

  @override
  String highlightRemovedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Surlignages supprimés.',
      one: 'Surlignage supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get introductionLabel => 'Introduction';

  @override
  String get strongsLabel => 'Strong';

  @override
  String get strongsHebrew => 'Hébreu';

  @override
  String get strongsGreek => 'Grec';

  @override
  String get strongsPronunciation => 'Prononciation';

  @override
  String get strongsOrigin => 'Origine';

  @override
  String get strongsDefinition => 'Définition';

  @override
  String get strongsKjvUsage => 'Traductions dans la KJV';

  @override
  String get strongsFindVerses => 'Trouver tous les versets';

  @override
  String get strongsWordsTitle => 'Mots Strong';

  @override
  String get strongsWordsHint => 'Touchez un mot pour le consulter.';

  @override
  String get strongsLexiconCredit => 'Le texte du dictionnaire de Strong (James Strong, 1890/1894) est dans le domaine public ; il a été préparé pour l\'usage numérique par OpenScriptures, David Troidl, David Instone-Brewer et Ulrik Petersen.';

  @override
  String strongsNoEntry(String id) {
    return 'Aucune entrée de dictionnaire pour $id.';
  }

  @override
  String strongsConcordanceTitle(String id) {
    return 'Versets avec Strong $id';
  }

  @override
  String get settingsBookNamesTitle => 'Noms des livres';

  @override
  String get settingsBookNamesSubtitle => 'Choisissez d\'où viennent les noms des livres de la Bible.';

  @override
  String get bookNamesFromTranslation => 'De la traduction';

  @override
  String get bookNamesAppLanguage => 'Langue de l\'application';

  @override
  String get bookNamesBoth => 'Les deux';

  @override
  String get noteDetailsTitle => 'Détails de la note';

  @override
  String get highlightDetailsTitle => 'Détails du surlignage';

  @override
  String get openInReaderAction => 'Ouvrir dans le lecteur';

  @override
  String get newNoteTitle => 'Nouvelle note';

  @override
  String get editNoteTitle => 'Modifier la note';

  @override
  String removeVerseDescription(Object reference) {
    return '$reference sera détaché de cette note.';
  }

  @override
  String translationNotInstalledOpeningIn(Object translation, Object fallback) {
    return '« $translation » n\'est pas installée. Ouverture dans $fallback.';
  }

  @override
  String translationNotInstalledOpeningCurrent(Object translation) {
    return '« $translation » n\'est pas installée. Ouverture dans la traduction actuelle.';
  }

  @override
  String get couldNotOpenReferenceMessage => 'Impossible d\'ouvrir la référence.';

  @override
  String get notesEmptyMessage => 'Aucune note ni aucun surlignage enregistré pour l\'instant. Sélectionnez un verset dans le lecteur pour en créer un.';

  @override
  String get notesNoMatchMessage => 'Aucune note ne correspond à votre recherche ou à vos filtres.';

  @override
  String get clearFiltersAction => 'Effacer les filtres';

  @override
  String get deleteNoteDescription => 'Cette note et tous ses versets liés seront supprimés définitivement.';

  @override
  String get failedToDeleteNote => 'Impossible de supprimer la note.';

  @override
  String failedToLoadNotes(Object error) {
    return 'Impossible de charger les notes : $error';
  }

  @override
  String get notesTitle => 'Notes';

  @override
  String get searchNotesTooltip => 'Rechercher dans les notes';

  @override
  String get searchNotesHint => 'Rechercher des notes, des étiquettes ou un verset comme Jean 3:16';

  @override
  String get filterTypeLabel => 'Type';

  @override
  String get filterTranslationLabel => 'Traduction';

  @override
  String get filterTagsLabel => 'Étiquettes';

  @override
  String downloadOnlyHttps(Object scheme) {
    return 'Les téléchargements doivent utiliser https:// (reçu « $scheme:// »).';
  }

  @override
  String downloadTooLarge(int limit) {
    return 'Le fichier dépasse la limite de téléchargement de $limit Mo.';
  }

  @override
  String downloadExceededLimit(int limit) {
    return 'Le téléchargement a dépassé la limite de $limit Mo et a été interrompu.';
  }

  @override
  String get downloadTimedOut => 'Délai dépassé. Vérifiez votre connexion Internet et réessayez.';

  @override
  String downloadRequestFailed(Object error) {
    return 'La requête a échoué : $error';
  }

  @override
  String get downloadIntegrityFailed => 'Le fichier téléchargé a échoué à la vérification d\'intégrité (SHA-256 différent). Il a peut-être été corrompu ou modifié — veuillez réessayer.';

  @override
  String translationNotFoundMessage(Object id) {
    return 'Traduction $id introuvable.';
  }

  @override
  String get onlyImportedCanBeDeleted => 'Seules les traductions importées peuvent être supprimées.';

  @override
  String get importedMustBeDeleted => 'Les traductions importées doivent être supprimées, et non retirées comme des téléchargements.';

  @override
  String get bundledCannotBeRemoved => 'Les traductions intégrées ne peuvent pas être retirées.';

  @override
  String get importFileMissing => 'Le fichier de Bible sélectionné n\'existe pas.';

  @override
  String get importNoBooks => 'Le fichier sélectionné ne contenait aucun livre de la Bible.';

  @override
  String get importInvalidAbbreviation => 'Veuillez saisir une abréviation valide.';

  @override
  String get importSqliteNoBooks => 'La base de données SQLite sélectionnée ne contenait aucun livre de la Bible.';

  @override
  String importAbbreviationExists(Object abbreviation) {
    return 'Une traduction avec l\'abréviation $abbreviation existe déjà.';
  }

  @override
  String get archiveTooLarge => 'Ce fichier ZIP déclare plus de données décompressées que l\'application n\'en autorise et a été rejeté.';

  @override
  String get archiveInvalid => 'Ce fichier ZIP n\'a pas pu être ouvert. L\'archive semble invalide ou corrompue.';

  @override
  String get archiveNotText => 'Ce fichier n\'a pas pu être décodé comme du texte biblique.';

  @override
  String get archiveUsfmUnsupported => 'Ce ZIP contient des fichiers USFM, mais l\'importation USFM n\'est pas encore disponible. Utilisez plutôt un ZIP USFX ou une traduction XML.';

  @override
  String get archiveNoXml => 'Ce fichier ZIP ne contenait aucun fichier XML de Bible pris en charge.';

  @override
  String noDownloadArtifactMessage(Object name) {
    return 'Aucun téléchargement compatible n\'est disponible pour $name.';
  }

  @override
  String sessionReadUnavailableMessage(Object name) {
    return 'L\'ouverture de $name pour cette session n\'est pas encore disponible. Téléchargez-la d\'abord.';
  }

  @override
  String remoteNoBooksMessage(Object name) {
    return 'La traduction $name ne contenait aucun livre de la Bible.';
  }

  @override
  String downloadedSqliteNoBooksMessage(Object id) {
    return 'La traduction téléchargée $id ne contenait aucun livre de la Bible.';
  }

  @override
  String get menuPrayerList => 'Liste de prières';

  @override
  String get prayerRemoved => 'Retiré de votre liste de prière';

  @override
  String get prayerUndo => 'Annuler';

  @override
  String get prayerEmptyTitle => 'Votre liste de prière est vide';

  @override
  String get verseOfDayTitle => 'Verset du jour';

  @override
  String get verseOfDayReadInContext => 'Lire dans le contexte';

  @override
  String get verseOfDayCopy => 'Copier le verset';

  @override
  String get verseOfDayCopied => 'Verset copié';

  @override
  String get verseOfDayLoadError => 'Le verset d\'aujourd\'hui n\'a pas pu être chargé. Veuillez réessayer.';

  @override
  String get verseOfDayUnavailable => 'Le verset d\'aujourd\'hui n\'est pas disponible pour le moment.';

  @override
  String get homeGreetingMorning => 'Bonjour';

  @override
  String get homeGreetingAfternoon => 'Bon après-midi';

  @override
  String get homeGreetingEvening => 'Bonsoir';

  @override
  String get homeContinueReading => 'Continuer la lecture';

  @override
  String get verseOfDayShare => 'Partager le verset';

  @override
  String get verseOfDayPreviousDays => 'Jours précédents';

  @override
  String get verseOfDayPreviousDay => 'Jour précédent';

  @override
  String get verseOfDayNextDay => 'Jour suivant';

  @override
  String get verseOfDayPickDate => 'Choisir une date';

  @override
  String get verseOfDayToday => 'Aujourd\'hui';

  @override
  String get verseOfDayYesterday => 'Hier';

  @override
  String get verseOfDayDayUnavailable => 'Le verset de ce jour n\'est pas disponible.';

  @override
  String get prayerEmptyMessage => 'Ajoutez les personnes, événements et demandes dont vous voulez vous souvenir dans la prière. Glissez une prière vers la gauche pour la retirer.';

  @override
  String prayerTabPraying(int count) {
    return 'En prière ($count)';
  }

  @override
  String prayerTabAnswered(int count) {
    return 'Exaucées ($count)';
  }

  @override
  String get prayerAddAction => 'Ajouter une prière';

  @override
  String get prayerStartPrayingTitle => 'Temps de prière';

  @override
  String get prayerStartPraying => 'Commencer';

  @override
  String prayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prières',
      one: '1 prière',
    );
    return '$_temp0';
  }

  @override
  String prayerAnsweredOn(String date) {
    return 'Exaucée le $date';
  }

  @override
  String get prayerAnsweredEmptyTitle => 'Aucune prière exaucée pour l\'instant';

  @override
  String get prayerAnsweredEmptyMessage => 'Quand une prière est exaucée, marquez-la comme exaucée : elle viendra ici, en souvenir de la fidélité de Dieu.';

  @override
  String get prayerNewTitle => 'Nouvelle prière';

  @override
  String get prayerEditTitle => 'Prière';

  @override
  String get prayerNotFound => 'Cette prière a été retirée.';

  @override
  String get prayerTitleLabel => 'Prière';

  @override
  String get prayerTitleHint => 'Pour qui ou pour quoi priez-vous ?';

  @override
  String get prayerDetailsLabel => 'Détails';

  @override
  String get prayerDetailsHint => 'Ce que vous voulez retenir (facultatif)';

  @override
  String get prayerVerseAdd => 'Ajouter un verset';

  @override
  String get prayerVerseRemove => 'Retirer le verset';

  @override
  String get prayerVerseShow => 'Lire ce passage';

  @override
  String get prayerVerseChange => 'Modifier';

  @override
  String get prayerBackToPrayer => 'Retour à la prière';

  @override
  String get prayerMarkAnswered => 'Marquer comme exaucée';

  @override
  String get prayerMoveBack => 'Remettre en prière';

  @override
  String get prayerDelete => 'Supprimer la prière';

  @override
  String get prayerAnswerEdit => 'Modifier la réponse';

  @override
  String get prayerAnswerDialogTitle => 'Comment a-t-elle été exaucée ?';

  @override
  String get prayerAnswerDialogHint => 'Facultatif';

  @override
  String get prayerDiscardTitle => 'Abandonner vos modifications ?';

  @override
  String get prayerDiscardAction => 'Abandonner';

  @override
  String get prayerKeepEditing => 'Continuer';

  @override
  String prayerProgress(int current, int total) {
    return '$current sur $total';
  }

  @override
  String get prayerAmen => 'Amen';

  @override
  String get prayerNext => 'Suivant';

  @override
  String get prayerAnsweredAction => 'Exaucée';

  @override
  String get prayerSessionNone => 'Revenez quand vous serez prêt à prier.';

  @override
  String prayerSessionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez prié pour $count sujets.',
      one: 'Vous avez prié pour 1 sujet.',
    );
    return '$_temp0';
  }

  @override
  String get prayerSessionClose => 'Terminé';

  @override
  String get prayerReminderTitle => 'Rappel quotidien';

  @override
  String get prayerReminderSubtitle => 'Une notification chaque jour pour prier';

  @override
  String get prayerReminderTime => 'Heure';

  @override
  String get prayerReminderDenied => 'Les notifications sont désactivées pour From Gravel Hill Bible. Autorisez-les dans les réglages de l\'appareil pour recevoir le rappel.';

  @override
  String get prayerReminderNotificationTitle => 'Temps de prière';

  @override
  String get prayerReminderNotificationBody => 'Prenez un moment avec votre liste de prière.';

  @override
  String get prayerSelectionAction => 'Prier';

  @override
  String get menuVersesOfTheDay => 'Verset du jour';

  @override
  String get menuHelp => 'Aide';

  @override
  String get menuDonate => 'Faire un don';

  @override
  String get menuGitHubRepository => 'Dépôt GitHub';

  @override
  String get comingSoonFeatureFallback => 'Fonctionnalité';

  @override
  String comingSoonTitle(Object title) {
    return '$title n\'est pas encore disponible.';
  }

  @override
  String get comingSoonBody => 'Cette entrée de menu est désormais redirigée volontairement au lieu de pointer vers un écran inexistant.';

  @override
  String get otherPageTitle => 'Autre page';

  @override
  String get otherPageBody => 'Cette page ne fait pas partie des onglets du bas';

  @override
  String downloadHttpError(int code) {
    return 'Le serveur a répondu par une erreur (HTTP $code).';
  }

  @override
  String get downloadConnectionFailed => 'Connexion impossible. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get syncReconnectHint => 'Touchez Synchroniser maintenant pour reconnecter Google Drive.';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get termsOfServiceTitle => 'Conditions d\'utilisation';

  @override
  String get webSyncIntroTitle => 'Protéger vos notes ?';

  @override
  String get webSyncIntroWhy => 'Connectez-vous avec Google pour sauvegarder vos notes et surlignages et les garder identiques sur tous vos appareils. Dans l\'application web, c\'est d\'autant plus important : les notes sont enregistrées dans ce navigateur, et effacer ses données de navigation les supprimerait.';

  @override
  String get webSyncIntroPrivacy => 'Elles sont enregistrées uniquement dans un dossier privé de l\'application, dans votre propre Google Drive. L\'application ne peut pas voir vos autres fichiers, et il n\'existe aucun serveur From Gravel Hill Bible.';

  @override
  String get webSyncIntroLater => 'Vous pouvez l\'activer à tout moment dans Paramètres → Synchronisation.';

  @override
  String get notNowAction => 'Plus tard';

  @override
  String syncSignedInAs(Object email) {
    return 'Connecté en tant que $email. Vos notes seront synchronisées.';
  }

  @override
  String get prayerBackupExport => 'Exporter la liste de prières';

  @override
  String get prayerBackupImport => 'Importer la liste de prières';

  @override
  String get prayerBackupHint => 'Enregistrez votre liste de prières dans un fichier, ou ajoutez des noms depuis un fichier. Un fichier texte avec un nom par ligne fonctionne aussi.';

  @override
  String get prayerBackupSubject => 'Liste de prières';

  @override
  String get prayerBackupExported => 'Liste de prières exportée.';

  @override
  String get prayerBackupEmpty => 'Votre liste de prières est vide : il n\'y a rien à exporter.';

  @override
  String prayerBackupExportFailed(Object error) {
    return 'Échec de l\'exportation : $error';
  }

  @override
  String get prayerBackupInvalid => 'Ce fichier n\'est pas une liste de prières. Utilisez un fichier exporté depuis cette application ou un fichier texte avec un nom par ligne.';

  @override
  String prayerBackupImportFailed(Object error) {
    return 'Échec de l\'importation : $error';
  }

  @override
  String prayerBackupImportApplied(int applied, int total) {
    return '$applied entrées sur $total importées.';
  }

  @override
  String prayerBackupImportNothing(int total) {
    return 'Rien de nouveau : les $total entrées sont déjà dans votre liste.';
  }

  @override
  String get addToNoteAction => 'Ajouter à une note';

  @override
  String get addToNoteTooltip => 'Ajouter à une note existante';

  @override
  String get addToNoteCardAction => 'Ajouter';

  @override
  String get alreadyInNoteLabel => 'Déjà ajouté';

  @override
  String addedToNoteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets ajoutés à la note.',
      one: 'Verset ajouté à la note.',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInNoteMessage => 'Déjà dans cette note.';

  @override
  String get addToNoteEmptyMessage => 'Aucune note pour l\'instant. Utilisez Note pour en commencer une.';

  @override
  String get addToNoteFailed => 'Impossible d’ajouter à la note. Veuillez réessayer.';

  @override
  String get menuMemoryGame => 'Jeu de mémoire';

  @override
  String get syncTypeMemoryVerses => 'Versets à mémoriser';

  @override
  String get syncTypeMemoryVersesSubtitle => 'Versets que vous mémorisez, avec étiquettes, progression et série';

  @override
  String get deleteDataMemoryVersesHint => 'Inclut la progression du jeu et votre série';

  @override
  String get memorizeAction => 'Mémoriser';

  @override
  String memoryVerseLimit(int count) {
    return 'Un verset à mémoriser peut contenir jusqu\'à $count versets';
  }

  @override
  String get memoryOneBookOnly => 'Choisissez des versets d\'un seul livre à mémoriser';

  @override
  String get memoryAddTitle => 'Ajouter un verset';

  @override
  String get memoryChoosePassage => 'Choisir un verset';

  @override
  String get memoryThroughVerse => 'Jusqu\'au verset';

  @override
  String get memoryWhichVerses => 'Quels versets ?';

  @override
  String get memoryTagsLabel => 'Étiquettes';

  @override
  String get memoryTagsHint => 'Ajoutez une étiquette, comme Réconfort ou Psaumes';

  @override
  String get memoryTextUnavailable => 'Ce passage ne figure dans aucune Bible de cet appareil.';

  @override
  String get memoryAddedMessage => 'Ajouté au jeu de mémoire';

  @override
  String get memoryAlreadySavedMessage => 'Déjà dans le jeu de mémoire';

  @override
  String get memoryOpenAction => 'Ouvrir';

  @override
  String get memoryEmptyTitle => 'Aucun verset pour l\'instant';

  @override
  String get memoryEmptyMessage => 'Sélectionnez des versets dans la Bible et touchez Mémoriser, ou ajoutez-en un ici.';

  @override
  String get memoryAddVerseAction => 'Ajouter un verset';

  @override
  String get memoryPlayAction => 'Jouer';

  @override
  String get memoryAllTags => 'Tous';

  @override
  String memoryDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets à réviser',
      one: '1 verset à réviser',
      zero: 'Rien à réviser',
    );
    return '$_temp0';
  }

  @override
  String memoryNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux versets',
      one: '1 nouveau verset',
    );
    return '$_temp0';
  }

  @override
  String memoryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count jours',
      one: 'Série de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String memoryXpToday(int xp, int goal) {
    return '$xp / $goal XP aujourd\'hui';
  }

  @override
  String memoryMasteredCount(int count) {
    return '$count mémorisés';
  }

  @override
  String get memoryModeMixed => 'Mélangé';

  @override
  String get memoryModeFillBlanks => 'Texte à trous';

  @override
  String get memoryModeWordOrder => 'Remettre en ordre';

  @override
  String get memoryModeTypeIt => 'Taper';

  @override
  String get memoryStatusNew => 'Nouveau';

  @override
  String get memoryStatusDue => 'À réviser aujourd\'hui';

  @override
  String memoryStatusDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'À réviser dans $count jours',
      one: 'À réviser demain',
    );
    return '$_temp0';
  }

  @override
  String memoryLevelSemantics(int level, int max) {
    return 'Niveau $level sur $max';
  }

  @override
  String get memoryRemovedMessage => 'Verset supprimé';

  @override
  String get memorySettingsTitle => 'Paramètres du jeu';

  @override
  String get memoryDailyGoalLabel => 'Objectif quotidien';

  @override
  String memoryXpAmount(int xp) {
    return '$xp XP';
  }

  @override
  String get memoryHeartsLabel => 'Cœurs';

  @override
  String get memoryHeartsSubtitle => 'Chaque erreur coûte un cœur ; la partie s\'arrête quand il n\'y en a plus';

  @override
  String get memoryNoVersesForTags => 'Aucun verset avec ces étiquettes';

  @override
  String get memoryPractiseVerseAction => 'S\'entraîner sur ce verset';

  @override
  String memoryPlayedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Joué $count fois',
      one: 'Joué une fois',
      zero: 'Pas encore joué',
    );
    return '$_temp0';
  }

  @override
  String get memoryLearnTitle => 'Lisez-le';

  @override
  String get memoryLearnHint => 'Lisez le verset à voix haute, puis continuez.';

  @override
  String get memoryFillTitle => 'Complétez les trous';

  @override
  String get memoryOrderTitle => 'Remettez les mots dans l\'ordre';

  @override
  String get memoryTypeTitle => 'Tapez la première lettre de chaque mot';

  @override
  String memoryPartOf(int index, int count) {
    return 'Partie $index sur $count';
  }

  @override
  String get memoryContinue => 'Continuer';

  @override
  String get memoryPerfect => 'Parfait !';

  @override
  String get memoryWellDone => 'Bien joué';

  @override
  String memoryMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String get memoryOutOfHeartsTitle => 'Plus de cœurs';

  @override
  String get memoryOutOfHeartsMessage => 'Relisez le verset, puis réessayez.';

  @override
  String get memoryTryAgain => 'Réessayer';

  @override
  String get memoryDone => 'Terminé';

  @override
  String get memorySessionCompleteTitle => 'Partie terminée !';

  @override
  String memoryXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String memoryAccuracy(int percent) {
    return '$percent % de réussite';
  }

  @override
  String memoryLeveledUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets ont progressé',
      one: '1 verset a progressé',
    );
    return '$_temp0';
  }

  @override
  String get memoryGoalReached => 'Objectif du jour atteint !';

  @override
  String get memoryQuitTitle => 'Quitter la partie ?';

  @override
  String get memoryQuitMessage => 'Les XP déjà gagnés sont conservés.';

  @override
  String get memoryQuitAction => 'Quitter';

  @override
  String get memoryKeepPlaying => 'Continuer à jouer';

  @override
  String memoryHeartsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cœurs restants',
      one: '1 cœur restant',
    );
    return '$_temp0';
  }

  @override
  String get memoryTypeFieldLabel => 'Première lettre du mot suivant';

  @override
  String get memoryBlank => 'Trou';

  @override
  String get memoryCorrect => 'Correct';

  @override
  String get memoryNotQuite => 'Pas tout à fait';

  @override
  String get memoryNothingToPlay => 'Il n\'y a pas encore de verset à jouer ici.';

  @override
  String get memoryUndo => 'Annuler';
}
