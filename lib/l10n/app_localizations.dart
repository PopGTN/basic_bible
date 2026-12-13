import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('zh')
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @bible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get bible;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'This Bible app is a free project by PopGTN. It is a practice project for learning Flutter & Dart. The app allows reading the Bible, taking notes, TTS support, and more. It is inspired by apps like YouVersion Bible but with extra features and improved UI.'**
  String get aboutDescription;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @readerFootnotesTooltip.
  ///
  /// In en, this message translates to:
  /// **'View footnotes and references'**
  String get readerFootnotesTooltip;

  /// No description provided for @readerNotesTooltip.
  ///
  /// In en, this message translates to:
  /// **'View personal notes'**
  String get readerNotesTooltip;

  /// No description provided for @savedNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved Note'**
  String get savedNoteLabel;

  /// No description provided for @savedNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved Notes'**
  String get savedNotesLabel;

  /// No description provided for @openAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openAction;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @versionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get versionsTitle;

  /// No description provided for @searchTranslationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search translations'**
  String get searchTranslationsTooltip;

  /// No description provided for @importBibleFileAction.
  ///
  /// In en, this message translates to:
  /// **'Import Bible File'**
  String get importBibleFileAction;

  /// No description provided for @clearTranslationCacheAction.
  ///
  /// In en, this message translates to:
  /// **'Clear translation cache'**
  String get clearTranslationCacheAction;

  /// No description provided for @clearTranslationCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear translation cache?'**
  String get clearTranslationCacheTitle;

  /// No description provided for @clearTranslationCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'This removes downloaded translation files, imported source snapshots, and stale translation registry entries from local app storage. Bundled translations will remain available.'**
  String get clearTranslationCacheDescription;

  /// No description provided for @clearCacheAction.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCacheAction;

  /// No description provided for @clearedTranslationCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Translation cache cleared.'**
  String get clearedTranslationCacheMessage;

  /// No description provided for @couldNotClearTranslationCache.
  ///
  /// In en, this message translates to:
  /// **'Could not clear translation cache: {error}'**
  String couldNotClearTranslationCache(Object error);

  /// No description provided for @translationsFileTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Bible files'**
  String get translationsFileTypeLabel;

  /// No description provided for @unableToLoadTranslations.
  ///
  /// In en, this message translates to:
  /// **'Unable to load translations: {error}'**
  String unableToLoadTranslations(Object error);

  /// No description provided for @couldNotSwitchTranslation.
  ///
  /// In en, this message translates to:
  /// **'Could not switch translation: {error}'**
  String couldNotSwitchTranslation(Object error);

  /// No description provided for @importedTranslationMessage.
  ///
  /// In en, this message translates to:
  /// **'Imported {name}.'**
  String importedTranslationMessage(Object name);

  /// No description provided for @importFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailedMessage(Object error);

  /// No description provided for @deleteTranslationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTranslationTitle(Object name);

  /// No description provided for @deleteImportedTranslationDescription.
  ///
  /// In en, this message translates to:
  /// **'This removes the imported Bible from the app library and cache. The original file on disk will not be deleted.'**
  String get deleteImportedTranslationDescription;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @deletedTranslationMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}.'**
  String deletedTranslationMessage(Object name);

  /// No description provided for @couldNotDeleteTranslation.
  ///
  /// In en, this message translates to:
  /// **'Could not delete translation: {error}'**
  String couldNotDeleteTranslation(Object error);

  /// No description provided for @removeDownloadedTranslationTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} download?'**
  String removeDownloadedTranslationTitle(Object name);

  /// No description provided for @removeDownloadedTranslationDescription.
  ///
  /// In en, this message translates to:
  /// **'This removes the downloaded Bible from local app storage. It will stay in the library as a downloadable option so you can download it again later.'**
  String get removeDownloadedTranslationDescription;

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @removedLocalDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'Removed local download for {name}.'**
  String removedLocalDownloadMessage(Object name);

  /// No description provided for @couldNotRemoveDownload.
  ///
  /// In en, this message translates to:
  /// **'Could not remove download: {error}'**
  String couldNotRemoveDownload(Object error);

  /// No description provided for @moreActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActionsTooltip;

  /// No description provided for @deleteImportAction.
  ///
  /// In en, this message translates to:
  /// **'Delete import'**
  String get deleteImportAction;

  /// No description provided for @removeDownloadAction.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get removeDownloadAction;

  /// No description provided for @availableOfflineTooltip.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get availableOfflineTooltip;

  /// No description provided for @downloadTranslationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Download translation'**
  String get downloadTranslationTooltip;

  /// No description provided for @audioOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Audio options'**
  String get audioOptionsTooltip;

  /// No description provided for @bundledTranslationSource.
  ///
  /// In en, this message translates to:
  /// **'Bundled'**
  String get bundledTranslationSource;

  /// No description provided for @downloadedTranslationSource.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadedTranslationSource;

  /// No description provided for @downloadableTranslationSource.
  ///
  /// In en, this message translates to:
  /// **'Downloadable'**
  String get downloadableTranslationSource;

  /// No description provided for @importedTranslationSource.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get importedTranslationSource;

  /// No description provided for @importBibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Bible'**
  String get importBibleTitle;

  /// No description provided for @unableToPrepareImport.
  ///
  /// In en, this message translates to:
  /// **'Unable to prepare import: {error}'**
  String unableToPrepareImport(Object error);

  /// No description provided for @translationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation Details'**
  String get translationDetailsTitle;

  /// No description provided for @translationDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Set the library name, abbreviation, language code, and description before the import is saved.'**
  String get translationDetailsDescription;

  /// No description provided for @translationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get translationNameLabel;

  /// No description provided for @translationNameHint.
  ///
  /// In en, this message translates to:
  /// **'World English Bible'**
  String get translationNameHint;

  /// No description provided for @translationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a translation name.'**
  String get translationNameRequired;

  /// No description provided for @translationAbbreviationLabel.
  ///
  /// In en, this message translates to:
  /// **'Abbreviation'**
  String get translationAbbreviationLabel;

  /// No description provided for @translationAbbreviationHint.
  ///
  /// In en, this message translates to:
  /// **'WEB'**
  String get translationAbbreviationHint;

  /// No description provided for @translationAbbreviationHelp.
  ///
  /// In en, this message translates to:
  /// **'Used the same way built-in abbreviations like KJV and ASV are used.'**
  String get translationAbbreviationHelp;

  /// No description provided for @translationAbbreviationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an abbreviation.'**
  String get translationAbbreviationRequired;

  /// No description provided for @translationAbbreviationTaken.
  ///
  /// In en, this message translates to:
  /// **'That abbreviation is already in use.'**
  String get translationAbbreviationTaken;

  /// No description provided for @translationLanguageCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Language code'**
  String get translationLanguageCodeLabel;

  /// No description provided for @translationLanguageCodeHint.
  ///
  /// In en, this message translates to:
  /// **'en'**
  String get translationLanguageCodeHint;

  /// No description provided for @translationLanguageCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a short code like en, es, fr, or de.'**
  String get translationLanguageCodeHelp;

  /// No description provided for @translationLanguageCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a language code.'**
  String get translationLanguageCodeRequired;

  /// No description provided for @translationDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get translationDescriptionLabel;

  /// No description provided for @translationDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Imported from my_local_bible.xml or my_translation.sqlite'**
  String get translationDescriptionHint;

  /// No description provided for @importingAction.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importingAction;

  /// No description provided for @importTranslationAction.
  ///
  /// In en, this message translates to:
  /// **'Import Translation'**
  String get importTranslationAction;

  /// No description provided for @detectedFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Detected format: {format}'**
  String detectedFormatLabel(Object format);

  /// No description provided for @booksFoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Books found: {count}'**
  String booksFoundLabel(int count);

  /// No description provided for @searchTranslationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search translations...'**
  String get searchTranslationsHint;

  /// No description provided for @downloadedSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadedSectionHeader;

  /// No description provided for @availableSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableSectionHeader;

  /// No description provided for @downloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadAction;

  /// No description provided for @openForSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Open for session'**
  String get openForSessionAction;

  /// No description provided for @openedForSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} opened for this session.'**
  String openedForSessionMessage(Object name);

  /// No description provided for @couldNotOpenTranslation.
  ///
  /// In en, this message translates to:
  /// **'Could not open translation: {error}'**
  String couldNotOpenTranslation(Object error);

  /// No description provided for @downloadedTranslationMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} downloaded.'**
  String downloadedTranslationMessage(Object name);

  /// No description provided for @couldNotDownloadTranslation.
  ///
  /// In en, this message translates to:
  /// **'Could not download translation: {error}'**
  String couldNotDownloadTranslation(Object error);

  /// No description provided for @importNotAvailableOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Importing local Bible files is not available in the browser yet.'**
  String get importNotAvailableOnWeb;

  /// No description provided for @languageFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageFilterLabel;

  /// No description provided for @allLanguagesOption.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get allLanguagesOption;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguageTitle;

  /// No description provided for @readerFontTitle.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get readerFontTitle;

  /// No description provided for @readerFontSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get readerFontSystemDefault;

  /// No description provided for @readerFontSectionDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get readerFontSectionDefault;

  /// No description provided for @readerFontSectionBundled.
  ///
  /// In en, this message translates to:
  /// **'Included with the app'**
  String get readerFontSectionBundled;

  /// No description provided for @readerFontSectionImported.
  ///
  /// In en, this message translates to:
  /// **'Your fonts'**
  String get readerFontSectionImported;

  /// No description provided for @readerFontSectionInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed on this device'**
  String get readerFontSectionInstalled;

  /// No description provided for @readerFontImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import a font file'**
  String get readerFontImportAction;

  /// No description provided for @readerFontImportHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a .ttf or .otf file'**
  String get readerFontImportHint;

  /// No description provided for @readerFontFileTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get readerFontFileTypeLabel;

  /// No description provided for @readerFontRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove font'**
  String get readerFontRemoveTooltip;

  /// No description provided for @readerFontRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {fontName}?'**
  String readerFontRemoveTitle(Object fontName);

  /// No description provided for @readerFontRemoveDescription.
  ///
  /// In en, this message translates to:
  /// **'The imported font file will be deleted from this device.'**
  String get readerFontRemoveDescription;

  /// No description provided for @readerFontSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search installed fonts'**
  String get readerFontSearchHint;

  /// No description provided for @readerFontNoInstalled.
  ///
  /// In en, this message translates to:
  /// **'No installed fonts were found.'**
  String get readerFontNoInstalled;

  /// No description provided for @readerFontNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No fonts match “{query}”.'**
  String readerFontNoMatches(Object query);

  /// No description provided for @readerFontScanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Installed fonts can’t be listed on this platform'**
  String get readerFontScanUnsupported;

  /// No description provided for @readerFontScanUnsupportedHint.
  ///
  /// In en, this message translates to:
  /// **'Import a font file instead.'**
  String get readerFontScanUnsupportedHint;

  /// No description provided for @readerFontImported.
  ///
  /// In en, this message translates to:
  /// **'Imported {fontName}.'**
  String readerFontImported(Object fontName);

  /// No description provided for @readerFontLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'{fontName} could not be loaded.'**
  String readerFontLoadFailed(Object fontName);

  /// No description provided for @readerFontUnsupportedType.
  ///
  /// In en, this message translates to:
  /// **'Only .ttf and .otf font files can be imported.'**
  String get readerFontUnsupportedType;

  /// No description provided for @readerFontNotAFont.
  ///
  /// In en, this message translates to:
  /// **'That file does not look like a valid font.'**
  String get readerFontNotAFont;

  /// No description provided for @readerFontUnloadable.
  ///
  /// In en, this message translates to:
  /// **'That font file could not be loaded.'**
  String get readerFontUnloadable;

  /// No description provided for @readerFontImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import that font.'**
  String get readerFontImportFailed;

  /// No description provided for @readerFontDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove {fontName}.'**
  String readerFontDeleteFailed(Object fontName);

  /// No description provided for @readerFontPreviewSample.
  ///
  /// In en, this message translates to:
  /// **'In the beginning God created the heaven and the earth.'**
  String get readerFontPreviewSample;

  /// No description provided for @readerDecreaseTextSize.
  ///
  /// In en, this message translates to:
  /// **'Decrease text size'**
  String get readerDecreaseTextSize;

  /// No description provided for @readerIncreaseTextSize.
  ///
  /// In en, this message translates to:
  /// **'Increase text size'**
  String get readerIncreaseTextSize;

  /// No description provided for @readerLineSpacingTitle.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get readerLineSpacingTitle;

  /// No description provided for @readerLineSpacingCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get readerLineSpacingCompact;

  /// No description provided for @readerLineSpacingNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get readerLineSpacingNormal;

  /// No description provided for @readerLineSpacingRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get readerLineSpacingRelaxed;

  /// No description provided for @readerLineSpacingLoose.
  ///
  /// In en, this message translates to:
  /// **'Loose'**
  String get readerLineSpacingLoose;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'About this translation'**
  String get translationAboutAction;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get translationRightsLicenseLabel;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'Copyright notice'**
  String get translationRightsNoticeLabel;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get translationRightsPermissionsLabel;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'Public domain'**
  String get translationRightsPublicDomain;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'View license'**
  String get translationRightsViewLicense;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'Official source'**
  String get translationRightsSourceLabel;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'Full license notes'**
  String get translationRightsNotesAction;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'The rights holder does not permit downloading this translation in the app.'**
  String get translationRightsDownloadNotPermitted;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'No copyright or license information is available for this translation.'**
  String get translationRightsUnknown;

  /// Translation copyright/license sheet in the Bible versions library.
  ///
  /// In en, this message translates to:
  /// **'You imported this translation from a file, so the app has no copyright or license information for it. Make sure you have the right to use it.'**
  String get translationRightsUnknownImported;

  /// No description provided for @searchBibleHint.
  ///
  /// In en, this message translates to:
  /// **'Search the Bible'**
  String get searchBibleHint;

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @searchTypePrompt.
  ///
  /// In en, this message translates to:
  /// **'Type a word or phrase to search.'**
  String get searchTypePrompt;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed: {error}'**
  String searchFailed(Object error);

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No verses found.'**
  String get searchNoResults;

  /// No description provided for @searchResultsCapped.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {limit} verses. Add words to narrow it down.'**
  String searchResultsCapped(int limit);

  /// No description provided for @searchResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}}'**
  String searchResultCount(int count);

  /// No description provided for @searchScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Whole Bible'**
  String get searchScopeAll;

  /// No description provided for @searchScopeOldTestament.
  ///
  /// In en, this message translates to:
  /// **'Old Testament'**
  String get searchScopeOldTestament;

  /// No description provided for @searchScopeNewTestament.
  ///
  /// In en, this message translates to:
  /// **'New Testament'**
  String get searchScopeNewTestament;

  /// No description provided for @searchScopeCurrentBook.
  ///
  /// In en, this message translates to:
  /// **'This book'**
  String get searchScopeCurrentBook;

  /// No description provided for @searchScopeCurrentChapter.
  ///
  /// In en, this message translates to:
  /// **'This chapter'**
  String get searchScopeCurrentChapter;

  /// No description provided for @splitViewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Split view'**
  String get splitViewTooltip;

  /// No description provided for @closeSplitViewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close split view'**
  String get closeSplitViewTooltip;

  /// No description provided for @paneTranslationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Translation for this pane'**
  String get paneTranslationTooltip;

  /// No description provided for @couldNotLoadTranslation.
  ///
  /// In en, this message translates to:
  /// **'Could not load this translation: {error}'**
  String couldNotLoadTranslation(Object error);

  /// No description provided for @chapterNotFound.
  ///
  /// In en, this message translates to:
  /// **'Chapter not found'**
  String get chapterNotFound;

  /// No description provided for @noteDateFieldModified.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get noteDateFieldModified;

  /// No description provided for @noteDateFieldCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get noteDateFieldCreated;

  /// No description provided for @noteDateRangeAny.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get noteDateRangeAny;

  /// No description provided for @noteDateRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get noteDateRangeToday;

  /// No description provided for @noteDateRangePastWeek.
  ///
  /// In en, this message translates to:
  /// **'Past week'**
  String get noteDateRangePastWeek;

  /// No description provided for @noteDateRangePastMonth.
  ///
  /// In en, this message translates to:
  /// **'Past month'**
  String get noteDateRangePastMonth;

  /// No description provided for @noteDateRangePastYear.
  ///
  /// In en, this message translates to:
  /// **'Past year'**
  String get noteDateRangePastYear;

  /// No description provided for @noteTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteTypeNote;

  /// No description provided for @noteTypeHighlightOnly.
  ///
  /// In en, this message translates to:
  /// **'Highlight only'**
  String get noteTypeHighlightOnly;

  /// No description provided for @notesDateButton.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get notesDateButton;

  /// No description provided for @notesDateButtonCreated.
  ///
  /// In en, this message translates to:
  /// **'Date: Created'**
  String get notesDateButtonCreated;

  /// No description provided for @notesDateCreatedRange.
  ///
  /// In en, this message translates to:
  /// **'Created: {range}'**
  String notesDateCreatedRange(Object range);

  /// No description provided for @notesDateShowSection.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get notesDateShowSection;

  /// No description provided for @notesDateSortSection.
  ///
  /// In en, this message translates to:
  /// **'By date (newest first)'**
  String get notesDateSortSection;

  /// No description provided for @linkedVersesTitle.
  ///
  /// In en, this message translates to:
  /// **'Linked Verses'**
  String get linkedVersesTitle;

  /// No description provided for @showLessAction.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLessAction;

  /// No description provided for @showAllCountAction.
  ///
  /// In en, this message translates to:
  /// **'Show all (+{count})'**
  String showAllCountAction(int count);

  /// Tile for a book's single front-matter page (preface, glossary), which has no chapter number.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readFrontMatterAction;

  /// No description provided for @boldWordsOfJesusTitle.
  ///
  /// In en, this message translates to:
  /// **'Bold Words of Jesus'**
  String get boldWordsOfJesusTitle;

  /// No description provided for @boldWordsOfJesusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the words of Jesus in bold as well as red. Off by default, like most red-letter Bibles.'**
  String get boldWordsOfJesusSubtitle;

  /// No description provided for @openSourceLicensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get openSourceLicensesTitle;

  /// No description provided for @openSourceLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Libraries and code used by this app'**
  String get openSourceLicensesSubtitle;

  /// No description provided for @exportTranslationHelp.
  ///
  /// In en, this message translates to:
  /// **'Exports the SQLite file for a translation stored on this device. Download a translation from Translations to export it.'**
  String get exportTranslationHelp;

  /// No description provided for @noDownloadedTranslationsToExport.
  ///
  /// In en, this message translates to:
  /// **'No downloaded translations to export.'**
  String get noDownloadedTranslationsToExport;

  /// No description provided for @downloadNotificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Bible downloads'**
  String get downloadNotificationChannelName;

  /// No description provided for @downloadNotificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Progress of Bible translation downloads'**
  String get downloadNotificationChannelDescription;

  /// No description provided for @downloadNotificationStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get downloadNotificationStarting;

  /// No description provided for @downloadNotificationInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get downloadNotificationInstalling;

  /// No description provided for @downloadNotificationProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}'**
  String downloadNotificationProgressTitle(Object name);

  /// No description provided for @downloadNotificationDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} downloaded'**
  String downloadNotificationDoneTitle(Object name);

  /// No description provided for @downloadNotificationDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Ready to read offline.'**
  String get downloadNotificationDoneBody;

  /// No description provided for @downloadNotificationFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadNotificationFailedTitle;

  /// No description provided for @downloadNotificationFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Could not download {name}.'**
  String downloadNotificationFailedBody(Object name);

  /// No description provided for @playAudioTooltip.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get playAudioTooltip;

  /// No description provided for @splitFollowMainTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Split View At The Current Chapter'**
  String get splitFollowMainTitle;

  /// No description provided for @splitFollowMainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Each time split view opens, start the second pane at the chapter the main reader is on. Off by default: the pane stays where you left it until the app is relaunched.'**
  String get splitFollowMainSubtitle;

  /// No description provided for @searchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTooltip;

  /// No description provided for @readerOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reader options'**
  String get readerOptionsTooltip;

  /// No description provided for @relatedContentAction.
  ///
  /// In en, this message translates to:
  /// **'Related Content'**
  String get relatedContentAction;

  /// No description provided for @fontsAndSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Fonts & Settings'**
  String get fontsAndSettingsAction;

  /// No description provided for @continuousScrollingTitle.
  ///
  /// In en, this message translates to:
  /// **'Continuous Scrolling'**
  String get continuousScrollingTitle;

  /// No description provided for @documentModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Mode'**
  String get documentModeTitle;

  /// No description provided for @showNotesAcrossTranslationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Notes On Other Translations'**
  String get showNotesAcrossTranslationsTitle;

  /// No description provided for @allSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'All Settings'**
  String get allSettingsAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @addNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get addNoteAction;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @crossReferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cross-References'**
  String get crossReferencesTitle;

  /// No description provided for @noCrossReferences.
  ///
  /// In en, this message translates to:
  /// **'No cross-references available for this verse.'**
  String get noCrossReferences;

  /// No description provided for @couldNotParseReference.
  ///
  /// In en, this message translates to:
  /// **'Could not parse reference: {label}'**
  String couldNotParseReference(Object label);

  /// No description provided for @currentTranslationLabel.
  ///
  /// In en, this message translates to:
  /// **'Current translation'**
  String get currentTranslationLabel;

  /// No description provided for @backToDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Details'**
  String get backToDetailsAction;

  /// No description provided for @backToNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Note'**
  String get backToNoteAction;

  /// No description provided for @readerErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String readerErrorMessage(Object error);

  /// No description provided for @failedToLoadBible.
  ///
  /// In en, this message translates to:
  /// **'Failed to load Bible: {error}'**
  String failedToLoadBible(Object error);

  /// No description provided for @shareTextCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied, with a link to these verses.'**
  String get shareTextCopied;

  /// No description provided for @highlightAction.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get highlightAction;

  /// No description provided for @noteAction.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteAction;

  /// No description provided for @copyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyAction;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @noteHighlightsEditedFromNote.
  ///
  /// In en, this message translates to:
  /// **'Note highlights are edited from the note itself.'**
  String get noteHighlightsEditedFromNote;

  /// No description provided for @previewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable for this reference.'**
  String get previewUnavailable;

  /// No description provided for @openInBibleAction.
  ///
  /// In en, this message translates to:
  /// **'Open in Bible'**
  String get openInBibleAction;

  /// No description provided for @previousChapterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get previousChapterTooltip;

  /// No description provided for @nextChapterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get nextChapterTooltip;

  /// No description provided for @sourceDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Source details'**
  String get sourceDetailsTitle;

  /// No description provided for @quoteSpeakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Quote speaker'**
  String get quoteSpeakerLabel;

  /// No description provided for @lemmaLabel.
  ///
  /// In en, this message translates to:
  /// **'Lemma'**
  String get lemmaLabel;

  /// No description provided for @morphologyLabel.
  ///
  /// In en, this message translates to:
  /// **'Morphology'**
  String get morphologyLabel;

  /// No description provided for @translationNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Translation not available.'**
  String get translationNotAvailable;

  /// No description provided for @currentTranslationNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Current translation is not available.'**
  String get currentTranslationNotAvailable;

  /// No description provided for @saveNoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save note. Please try again.'**
  String get saveNoteFailed;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @noteFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteFieldLabel;

  /// No description provided for @noteFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Write your note here.'**
  String get noteFieldHint;

  /// No description provided for @primaryVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'Primary Verse'**
  String get primaryVerseTitle;

  /// No description provided for @removeVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove verse?'**
  String get removeVerseTitle;

  /// No description provided for @addVerseAction.
  ///
  /// In en, this message translates to:
  /// **'Add Verse'**
  String get addVerseAction;

  /// No description provided for @connectedHighlightTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected Highlight'**
  String get connectedHighlightTitle;

  /// No description provided for @noneOption.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneOption;

  /// No description provided for @connectedHighlightDescription.
  ///
  /// In en, this message translates to:
  /// **'This note will keep a connected verse highlight on its primary verse.'**
  String get connectedHighlightDescription;

  /// No description provided for @labelsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labelsFieldLabel;

  /// No description provided for @labelsFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Add a label'**
  String get labelsFieldHint;

  /// No description provided for @onlyStandaloneHighlightsRemovable.
  ///
  /// In en, this message translates to:
  /// **'Only standalone highlights can be removed here. Edit a note to change its highlight.'**
  String get onlyStandaloneHighlightsRemovable;

  /// No description provided for @noteVerseLimit.
  ///
  /// In en, this message translates to:
  /// **'Notes can be linked to up to {count} verses at once. Please select a smaller range.'**
  String noteVerseLimit(int count);

  /// No description provided for @deleteAnnotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get deleteAnnotationTitle;

  /// No description provided for @deleteAnnotationDescription.
  ///
  /// In en, this message translates to:
  /// **'This note or highlight will be permanently removed.'**
  String get deleteAnnotationDescription;

  /// No description provided for @noReferenceHistory.
  ///
  /// In en, this message translates to:
  /// **'No reference history yet.'**
  String get noReferenceHistory;

  /// No description provided for @recentReferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent References'**
  String get recentReferencesTitle;

  /// No description provided for @referencesTitle.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get referencesTitle;

  /// No description provided for @historyTooltip.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTooltip;

  /// No description provided for @searchBooksHint.
  ///
  /// In en, this message translates to:
  /// **'Search books'**
  String get searchBooksHint;

  /// No description provided for @chaptersLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get chaptersLabel;

  /// No description provided for @goToReference.
  ///
  /// In en, this message translates to:
  /// **'Go to {reference}'**
  String goToReference(Object reference);

  /// No description provided for @versesInChapter.
  ///
  /// In en, this message translates to:
  /// **'Verses in {chapter}'**
  String versesInChapter(Object chapter);

  /// No description provided for @keepOneTranslationMessage.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one translation on this device. Download or import another one before removing this one.'**
  String get keepOneTranslationMessage;

  /// No description provided for @hymnsTab.
  ///
  /// In en, this message translates to:
  /// **'Hymns'**
  String get hymnsTab;

  /// No description provided for @hymnSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Number, title, words or author'**
  String get hymnSearchHint;

  /// No description provided for @hymnSortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get hymnSortTooltip;

  /// No description provided for @hymnSortNumber.
  ///
  /// In en, this message translates to:
  /// **'By number'**
  String get hymnSortNumber;

  /// No description provided for @hymnSortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get hymnSortAlphabetical;

  /// No description provided for @hymnFavoritesOnly.
  ///
  /// In en, this message translates to:
  /// **'Show favorites'**
  String get hymnFavoritesOnly;

  /// No description provided for @hymnShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all hymns'**
  String get hymnShowAll;

  /// No description provided for @hymnCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Hymns'**
  String get hymnCountLabel;

  /// No description provided for @hymnNoResults.
  ///
  /// In en, this message translates to:
  /// **'No hymns match your search.'**
  String get hymnNoResults;

  /// No description provided for @hymnNoFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the star on a hymn to add it.'**
  String get hymnNoFavorites;

  /// No description provided for @hymnPickHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a hymn to read it here.'**
  String get hymnPickHint;

  /// No description provided for @hymnalLoadError.
  ///
  /// In en, this message translates to:
  /// **'This hymn book could not be opened.'**
  String get hymnalLoadError;

  /// No description provided for @hymnChorusLabel.
  ///
  /// In en, this message translates to:
  /// **'Chorus'**
  String get hymnChorusLabel;

  /// No description provided for @hymnOptionalChorus.
  ///
  /// In en, this message translates to:
  /// **'Optional chorus'**
  String get hymnOptionalChorus;

  /// No description provided for @hymnOptionalVerse.
  ///
  /// In en, this message translates to:
  /// **'Optional verse'**
  String get hymnOptionalVerse;

  /// No description provided for @hymnAddFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get hymnAddFavorite;

  /// No description provided for @hymnRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get hymnRemoveFavorite;

  /// No description provided for @hymnCopied.
  ///
  /// In en, this message translates to:
  /// **'Hymn copied'**
  String get hymnCopied;

  /// No description provided for @hymnPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get hymnPrint;

  /// No description provided for @hymnPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous hymn'**
  String get hymnPrevious;

  /// No description provided for @hymnNext.
  ///
  /// In en, this message translates to:
  /// **'Next hymn'**
  String get hymnNext;

  /// No description provided for @hymnDisplaySettings.
  ///
  /// In en, this message translates to:
  /// **'Display settings'**
  String get hymnDisplaySettings;

  /// No description provided for @hymnTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get hymnTextSize;

  /// No description provided for @hymnChorusEveryVerse.
  ///
  /// In en, this message translates to:
  /// **'Show chorus after every verse'**
  String get hymnChorusEveryVerse;

  /// No description provided for @hymnChorusEveryVerseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When off, the chorus appears once after verse 1, as in the printed book.'**
  String get hymnChorusEveryVerseSubtitle;

  /// No description provided for @hymnShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show author, meter and tune'**
  String get hymnShowDetails;

  /// No description provided for @hymnShowOptional.
  ///
  /// In en, this message translates to:
  /// **'Show optional verses and choruses'**
  String get hymnShowOptional;

  /// No description provided for @hymnAboutBook.
  ///
  /// In en, this message translates to:
  /// **'About this book'**
  String get hymnAboutBook;

  /// No description provided for @hymnReportConcern.
  ///
  /// In en, this message translates to:
  /// **'Report a copyright concern'**
  String get hymnReportConcern;

  /// No description provided for @hymnReportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the report page. Please try again later.'**
  String get hymnReportUnavailable;

  /// No description provided for @hymnalPublisher.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get hymnalPublisher;

  /// No description provided for @hymnalEdition.
  ///
  /// In en, this message translates to:
  /// **'Edition'**
  String get hymnalEdition;

  /// No description provided for @hymnalIsbn.
  ///
  /// In en, this message translates to:
  /// **'ISBN'**
  String get hymnalIsbn;

  /// No description provided for @hymnalCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get hymnalCopyright;

  /// No description provided for @hymnalPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get hymnalPermission;

  /// No description provided for @hymnalSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get hymnalSource;

  /// No description provided for @hymnalSourceBundled.
  ///
  /// In en, this message translates to:
  /// **'Included with the app'**
  String get hymnalSourceBundled;

  /// No description provided for @hymnalSourceImported.
  ///
  /// In en, this message translates to:
  /// **'Imported from a file on this device'**
  String get hymnalSourceImported;

  /// No description provided for @hymnalSourceRepository.
  ///
  /// In en, this message translates to:
  /// **'Downloaded from {source}'**
  String hymnalSourceRepository(String source);

  /// No description provided for @hymnalSourceBundledShort.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get hymnalSourceBundledShort;

  /// No description provided for @hymnalSourceImportedShort.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get hymnalSourceImportedShort;

  /// No description provided for @hymnalSourceRepositoryShort.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get hymnalSourceRepositoryShort;

  /// No description provided for @hymnalThirdPartyNotice.
  ///
  /// In en, this message translates to:
  /// **'This book did not come with the app. Its rights are the responsibility of whoever provided it.'**
  String get hymnalThirdPartyNotice;

  /// No description provided for @hymnalLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Hymn books'**
  String get hymnalLibraryTitle;

  /// No description provided for @hymnalManageBooks.
  ///
  /// In en, this message translates to:
  /// **'Manage hymn books'**
  String get hymnalManageBooks;

  /// No description provided for @hymnalInstalledSection.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get hymnalInstalledSection;

  /// No description provided for @hymnalAvailableSection.
  ///
  /// In en, this message translates to:
  /// **'Available from repositories'**
  String get hymnalAvailableSection;

  /// No description provided for @hymnalImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import a hymn book file'**
  String get hymnalImportFile;

  /// No description provided for @hymnalImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hymn book JSON files (.json or .json.gz)'**
  String get hymnalImportSubtitle;

  /// No description provided for @hymnalImported.
  ///
  /// In en, this message translates to:
  /// **'Added \"{title}\"'**
  String hymnalImported(String title);

  /// No description provided for @hymnalImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import: {error}'**
  String hymnalImportFailed(String error);

  /// No description provided for @hymnalOpenBook.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get hymnalOpenBook;

  /// No description provided for @hymnalDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\"?'**
  String hymnalDeleteTitle(String title);

  /// No description provided for @hymnalDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The book is removed from this device. Your favorites for it are kept in case you add it again.'**
  String get hymnalDeleteMessage;

  /// No description provided for @hymnalNoRepoBooks.
  ///
  /// In en, this message translates to:
  /// **'No hymn books are available from your repositories yet.'**
  String get hymnalNoRepoBooks;

  /// No description provided for @hymnalDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get hymnalDownload;

  /// No description provided for @hymnalDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get hymnalDownloaded;

  /// No description provided for @hymnalNotDownloadable.
  ///
  /// In en, this message translates to:
  /// **'Listed only — not offered for download'**
  String get hymnalNotDownloadable;

  /// No description provided for @hymnalDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String hymnalDownloadFailed(String error);

  /// No description provided for @manageRepositories.
  ///
  /// In en, this message translates to:
  /// **'Manage repositories'**
  String get manageRepositories;

  /// No description provided for @manageRepositoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where hymn books can be downloaded from'**
  String get manageRepositoriesSubtitle;

  /// No description provided for @repositoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Repositories'**
  String get repositoriesTitle;

  /// No description provided for @repositoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Repositories list hymn books you can download. The official repository is run by this app\'s developers; any others are run by third parties.'**
  String get repositoriesIntro;

  /// No description provided for @repositoryOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get repositoryOfficial;

  /// No description provided for @repositoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add repository'**
  String get repositoryAdd;

  /// No description provided for @repositoryUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Repository address (https://…)'**
  String get repositoryUrlLabel;

  /// No description provided for @repositoryCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get repositoryCheck;

  /// No description provided for @repositoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Added \"{name}\"'**
  String repositoryAdded(String name);

  /// No description provided for @repositoryAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add the repository: {error}'**
  String repositoryAddFailed(String error);

  /// No description provided for @repositoryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get repositoryRefresh;

  /// No description provided for @repositoryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get repositoryRemove;

  /// No description provided for @repositoryRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"?'**
  String repositoryRemoveTitle(String name);

  /// No description provided for @repositoryRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Hymn books downloaded from this repository will also be removed from this device.'**
  String get repositoryRemoveMessage;

  /// No description provided for @repositoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this repository right now.'**
  String get repositoryLoadFailed;

  /// No description provided for @repositoryMaintainer.
  ///
  /// In en, this message translates to:
  /// **'Maintained by {name}'**
  String repositoryMaintainer(String name);

  /// No description provided for @repositoryOwnerNote.
  ///
  /// In en, this message translates to:
  /// **'From the repository owner:'**
  String get repositoryOwnerNote;

  /// No description provided for @repositoryDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Third-party repository'**
  String get repositoryDisclaimerTitle;

  /// No description provided for @repositoryDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'This repository is run by a third party, not by the developers of this app. We do not host, review or distribute its content, and we cannot confirm that its owner has permission to share it. You are responsible for what you download. To report a copyright problem with a book from this repository, use \"Report a copyright concern\" on that book\'s About page, which contacts the repository owner.'**
  String get repositoryDisclaimerBody;

  /// No description provided for @repositoryDisclaimerAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand this content is not provided by this app'**
  String get repositoryDisclaimerAccept;

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal & takedown requests'**
  String get legalTitle;

  /// No description provided for @legalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Content rights, third-party sources and how to request removal'**
  String get legalSubtitle;

  /// No description provided for @legalBundledHeading.
  ///
  /// In en, this message translates to:
  /// **'Content included with the app'**
  String get legalBundledHeading;

  /// No description provided for @legalBundledBody.
  ///
  /// In en, this message translates to:
  /// **'Hymn books included with the app are distributed with their publishers\' permission. Each book\'s copyright and permission notices are shown on its About page and are added to every hymn you copy, share or print.'**
  String get legalBundledBody;

  /// No description provided for @legalThirdPartyHeading.
  ///
  /// In en, this message translates to:
  /// **'Third-party repositories'**
  String get legalThirdPartyHeading;

  /// No description provided for @legalThirdPartyBody.
  ///
  /// In en, this message translates to:
  /// **'Repositories you add yourself are run by other people. Their content is not hosted, reviewed or distributed by the developers of this app, and we make no promise that their owners have the right to share it. Requests about that content should go to the repository owner, whose contact is shown on each book\'s About page.'**
  String get legalThirdPartyBody;

  /// No description provided for @legalImportedHeading.
  ///
  /// In en, this message translates to:
  /// **'Files you import'**
  String get legalImportedHeading;

  /// No description provided for @legalImportedBody.
  ///
  /// In en, this message translates to:
  /// **'Imported files stay on your device and are never shared by the app. Only import files you have the right to use.'**
  String get legalImportedBody;

  /// No description provided for @legalTakedownHeading.
  ///
  /// In en, this message translates to:
  /// **'Takedown requests'**
  String get legalTakedownHeading;

  /// No description provided for @legalTakedownBody.
  ///
  /// In en, this message translates to:
  /// **'If you hold the rights to content included with the app or listed in the official repository and want it removed, send a takedown request. Name the book and hymn numbers, the work you own, and how we can reach you. Once a request is confirmed, the content is withdrawn from the official repository, and withdrawn books are removed from devices the next time the app refreshes its repositories.'**
  String get legalTakedownBody;

  /// No description provided for @legalReportButton.
  ///
  /// In en, this message translates to:
  /// **'Send a takedown request'**
  String get legalReportButton;

  /// No description provided for @hymnCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hymn} other{{count} hymns}}'**
  String hymnCount(int count);

  /// No description provided for @repositoryGuide.
  ///
  /// In en, this message translates to:
  /// **'How repositories work, and how to make your own'**
  String get repositoryGuide;

  /// No description provided for @hymnalNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this hymn book'**
  String get hymnalNameTitle;

  /// No description provided for @hymnalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get hymnalNameLabel;

  /// No description provided for @hymnalNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get hymnalNameRequired;

  /// No description provided for @hymnalShortNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Short name (optional)'**
  String get hymnalShortNameLabel;

  /// No description provided for @hymnalShortNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown at the top of the Hymns tab, e.g. BHB'**
  String get hymnalShortNameHelper;

  /// No description provided for @hymnalImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get hymnalImportAction;

  /// No description provided for @hymnalImportFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Found 1 hymn.} other{Found {count} hymns.}}'**
  String hymnalImportFound(int count);

  /// No description provided for @hymnalImportReplaces.
  ///
  /// In en, this message translates to:
  /// **'This book is already on this device. Importing replaces it; your favorites are kept.'**
  String get hymnalImportReplaces;

  /// No description provided for @hymnalRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get hymnalRename;

  /// No description provided for @hymnalRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get hymnalRenameAction;

  /// No description provided for @hymnalImportGuide.
  ///
  /// In en, this message translates to:
  /// **'How to import'**
  String get hymnalImportGuide;

  /// No description provided for @hymnalMakeGuide.
  ///
  /// In en, this message translates to:
  /// **'Make your own hymn book file'**
  String get hymnalMakeGuide;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get linkOpenFailed;

  /// No description provided for @reportChooseRoute.
  ///
  /// In en, this message translates to:
  /// **'How would you like to send it?'**
  String get reportChooseRoute;

  /// No description provided for @reportByEmail.
  ///
  /// In en, this message translates to:
  /// **'Email {email}'**
  String reportByEmail(String email);

  /// No description provided for @reportByEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Private. Opens your email app.'**
  String get reportByEmailSubtitle;

  /// No description provided for @reportByGitHub.
  ///
  /// In en, this message translates to:
  /// **'Open a GitHub issue'**
  String get reportByGitHub;

  /// No description provided for @reportByGitHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Public: anyone can read it. Needs a GitHub account.'**
  String get reportByGitHubSubtitle;

  /// No description provided for @reportNoEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app opened. Write to {email}.'**
  String reportNoEmailApp(String email);

  /// No description provided for @hymnTextSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get hymnTextSmaller;

  /// No description provided for @hymnTextLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get hymnTextLarger;

  /// No description provided for @hymnOpenOnNumber.
  ///
  /// In en, this message translates to:
  /// **'Open a hymn when you type its number'**
  String get hymnOpenOnNumber;

  /// No description provided for @hymnOpenOnNumberSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Typing 122 in the search box opens hymn 122. If longer numbers start the same way (12 → 120–129), it opens after a short pause.'**
  String get hymnOpenOnNumberSubtitle;

  /// No description provided for @settingsAppStartup.
  ///
  /// In en, this message translates to:
  /// **'App Startup'**
  String get settingsAppStartup;

  /// No description provided for @settingsOpenBibleTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Bible Tab By Default'**
  String get settingsOpenBibleTabTitle;

  /// No description provided for @settingsOpenBibleTabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start on the Bible page instead of the Home tab when the app opens.'**
  String get settingsOpenBibleTabSubtitle;

  /// No description provided for @settingsBibleViewerSection.
  ///
  /// In en, this message translates to:
  /// **'Bible Viewer'**
  String get settingsBibleViewerSection;

  /// No description provided for @settingsShowIntroductionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Introductions'**
  String get settingsShowIntroductionsTitle;

  /// No description provided for @settingsShowIntroductionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show book introductions and front-matter blocks when they exist.'**
  String get settingsShowIntroductionsSubtitle;

  /// No description provided for @settingsBoldDivineNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Bold Divine Name (LORD)'**
  String get settingsBoldDivineNameTitle;

  /// No description provided for @settingsBoldDivineNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display the divine name (LORD / Yahweh) in bold. Off by default — turn on if your translation marks it.'**
  String get settingsBoldDivineNameSubtitle;

  /// No description provided for @settingsUnderlineProperNamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Underline Proper Names'**
  String get settingsUnderlineProperNamesTitle;

  /// No description provided for @settingsUnderlineProperNamesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Underline proper nouns when the source marks them.'**
  String get settingsUnderlineProperNamesSubtitle;

  /// No description provided for @settingsHighlightStrongsTitle.
  ///
  /// In en, this message translates to:
  /// **'Highlight Strong\'s Words'**
  String get settingsHighlightStrongsTitle;

  /// No description provided for @settingsHighlightStrongsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Underline and colour words the source links to Strong\'s numbers or other word tags. Off by default.'**
  String get settingsHighlightStrongsSubtitle;

  /// No description provided for @settingsBracketAdditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bracket Translator Additions'**
  String get settingsBracketAdditionsTitle;

  /// No description provided for @settingsBracketAdditionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show translator-supplied words in [brackets]. Turn this off if you prefer italic-only rendering.'**
  String get settingsBracketAdditionsSubtitle;

  /// No description provided for @settingsSourceBoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Source Bold Styling'**
  String get settingsSourceBoldTitle;

  /// No description provided for @settingsSourceBoldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Respect bold-style emphasis from the source format for tags such as keywords and explicit bold spans.'**
  String get settingsSourceBoldSubtitle;

  /// No description provided for @settingsSourceDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Source Details'**
  String get settingsSourceDetailsTitle;

  /// No description provided for @settingsSourceDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show study metadata such as Strong\'s numbers, lemmas, morphology, and quote speakers in the verse details sheet. Off by default.'**
  String get settingsSourceDetailsSubtitle;

  /// No description provided for @settingsVerseSelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Verse Selector'**
  String get settingsVerseSelectorTitle;

  /// No description provided for @settingsVerseSelectorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the reference picker to drill into verse selection instead of only picking chapters. Off by default.'**
  String get settingsVerseSelectorSubtitle;

  /// No description provided for @settingsNotesSection.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get settingsNotesSection;

  /// No description provided for @settingsConfirmUnlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Before Removing Linked Verses'**
  String get settingsConfirmUnlinkTitle;

  /// No description provided for @settingsConfirmUnlinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show a confirmation dialog before unlinking a verse from a note.'**
  String get settingsConfirmUnlinkSubtitle;

  /// No description provided for @showNotesAcrossTranslationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show notes and highlights on a verse even if they were saved while reading a different translation. Off by default.'**
  String get showNotesAcrossTranslationsSubtitle;

  /// No description provided for @settingsAdvancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get settingsAdvancedTitle;

  /// No description provided for @settingsAdvancedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Developer tools — export translation databases'**
  String get settingsAdvancedSubtitle;

  /// No description provided for @advancedWarning.
  ///
  /// In en, this message translates to:
  /// **'These tools are intended for development and debugging. Exported database files contain parsed Bible content — verify you have the right to redistribute a translation before sharing it.'**
  String get advancedWarning;

  /// No description provided for @advancedCatalogUrlSaved.
  ///
  /// In en, this message translates to:
  /// **'Translation catalog URL saved.'**
  String get advancedCatalogUrlSaved;

  /// No description provided for @advancedCatalogUrlReset.
  ///
  /// In en, this message translates to:
  /// **'Translation catalog URL reset to default.'**
  String get advancedCatalogUrlReset;

  /// No description provided for @advancedCouldNotSaveCatalog.
  ///
  /// In en, this message translates to:
  /// **'Could not save catalog URL: {error}'**
  String advancedCouldNotSaveCatalog(Object error);

  /// No description provided for @advancedCouldNotResetCatalog.
  ///
  /// In en, this message translates to:
  /// **'Could not reset catalog URL: {error}'**
  String advancedCouldNotResetCatalog(Object error);

  /// No description provided for @advancedExportHeading.
  ///
  /// In en, this message translates to:
  /// **'Export Translation Databases'**
  String get advancedExportHeading;

  /// No description provided for @advancedWebExportNotice.
  ///
  /// In en, this message translates to:
  /// **'Browser builds can read and cache translations, but exporting cached database files is not available on web yet.'**
  String get advancedWebExportNotice;

  /// No description provided for @advancedFailedToLoadTranslations.
  ///
  /// In en, this message translates to:
  /// **'Failed to load translations: {error}'**
  String advancedFailedToLoadTranslations(Object error);

  /// No description provided for @advancedCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation Catalog URL'**
  String get advancedCatalogTitle;

  /// No description provided for @advancedCatalogDescription.
  ///
  /// In en, this message translates to:
  /// **'Override the remote JSON catalog used to load available translations. Leave blank or tap Reset to go back to the built-in default source.'**
  String get advancedCatalogDescription;

  /// No description provided for @advancedCatalogUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Catalog URL'**
  String get advancedCatalogUrlLabel;

  /// No description provided for @advancedCatalogUsingDefault.
  ///
  /// In en, this message translates to:
  /// **'Using built-in default catalog endpoint.'**
  String get advancedCatalogUsingDefault;

  /// No description provided for @advancedCatalogUsingCustom.
  ///
  /// In en, this message translates to:
  /// **'Using custom catalog endpoint override.'**
  String get advancedCatalogUsingCustom;

  /// No description provided for @advancedCatalogDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default: {url}'**
  String advancedCatalogDefaultLabel(Object url);

  /// No description provided for @advancedResetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset To Default'**
  String get advancedResetToDefault;

  /// No description provided for @advancedCatalogUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a full URL like https://example.com/catalog.json'**
  String get advancedCatalogUrlInvalid;

  /// No description provided for @advancedCatalogUrlNeedsHttps.
  ///
  /// In en, this message translates to:
  /// **'Catalog URLs must use https:// (http:// is only allowed for localhost).'**
  String get advancedCatalogUrlNeedsHttps;

  /// No description provided for @advancedExportCompleted.
  ///
  /// In en, this message translates to:
  /// **'Export completed for {name}.'**
  String advancedExportCompleted(Object name);

  /// No description provided for @advancedExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String advancedExportFailed(Object error);

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncUnavailableOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Google sync is not available in the browser'**
  String get syncUnavailableOnWeb;

  /// No description provided for @syncUnavailableOnWebHint.
  ///
  /// In en, this message translates to:
  /// **'Use the mobile or desktop app to sync notes.'**
  String get syncUnavailableOnWebHint;

  /// No description provided for @syncNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sync is not configured for this build'**
  String get syncNotConfigured;

  /// No description provided for @syncNotConfiguredHint.
  ///
  /// In en, this message translates to:
  /// **'OAuth client ids are missing — see docs/google_sync_setup.md.'**
  String get syncNotConfiguredHint;

  /// No description provided for @syncSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get syncSignInTitle;

  /// No description provided for @syncSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your notes, highlights, prayer list and settings to your own Google Drive and sync them, along with where you are reading, across your devices.'**
  String get syncSignInSubtitle;

  /// No description provided for @syncModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync mode'**
  String get syncModeTitle;

  /// No description provided for @syncModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatic syncs after you change notes, your prayer list or settings, when you open the app and when you leave it. Manual sync only runs when you tap Sync now.'**
  String get syncModeDescription;

  /// No description provided for @syncContinueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading {place} from your other device?'**
  String syncContinueReading(Object place);

  /// No description provided for @syncContinueReadingAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get syncContinueReadingAction;

  /// No description provided for @syncModeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get syncModeAutomatic;

  /// No description provided for @syncModeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get syncModeManual;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// No description provided for @syncNotSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNotSyncedYet;

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {when}'**
  String syncLastSynced(Object when);

  /// No description provided for @syncJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get syncJustNow;

  /// No description provided for @syncMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String syncMinutesAgo(int count);

  /// No description provided for @syncHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String syncHoursAgo(int count);

  /// No description provided for @syncChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what to sync'**
  String get syncChooseTitle;

  /// No description provided for @syncChooseEverything.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get syncChooseEverything;

  /// No description provided for @syncChooseSome.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} items'**
  String syncChooseSome(int count, int total);

  /// No description provided for @syncChooseNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get syncChooseNothing;

  /// No description provided for @syncEverythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync everything'**
  String get syncEverythingTitle;

  /// No description provided for @syncEverythingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Also includes anything added to sync in future versions.'**
  String get syncEverythingSubtitle;

  /// No description provided for @syncTypeNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes and highlights'**
  String get syncTypeNotes;

  /// No description provided for @syncTypeNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your notes, highlights and the verses they are linked to'**
  String get syncTypeNotesSubtitle;

  /// No description provided for @syncTypePrayerList.
  ///
  /// In en, this message translates to:
  /// **'Prayer list'**
  String get syncTypePrayerList;

  /// No description provided for @syncTypePrayerListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Names and requests on your prayer list'**
  String get syncTypePrayerListSubtitle;

  /// No description provided for @syncTypeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get syncTypeSettings;

  /// No description provided for @syncTypeSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, language and how the Bible text is shown'**
  String get syncTypeSettingsSubtitle;

  /// No description provided for @syncTypeReadingPosition.
  ///
  /// In en, this message translates to:
  /// **'Reading position'**
  String get syncTypeReadingPosition;

  /// No description provided for @syncTypeReadingPositionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offers to continue where you stopped reading on another device'**
  String get syncTypeReadingPositionSubtitle;

  /// No description provided for @syncChooseFooter.
  ///
  /// In en, this message translates to:
  /// **'These choices apply to this device only. Turning an item off stops syncing it here; the copy already in your Google Drive is kept, and anything you change while it is off syncs when you turn it back on.'**
  String get syncChooseFooter;

  /// No description provided for @syncTypeHymnFavorites.
  ///
  /// In en, this message translates to:
  /// **'Hymn favourites'**
  String get syncTypeHymnFavorites;

  /// No description provided for @syncTypeHymnFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The hymns you starred, in every hymn book'**
  String get syncTypeHymnFavoritesSubtitle;

  /// No description provided for @syncTypeHymnBooks.
  ///
  /// In en, this message translates to:
  /// **'Hymn books'**
  String get syncTypeHymnBooks;

  /// No description provided for @syncTypeHymnBooksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which books you have. Books from a repository are offered for download on your other devices'**
  String get syncTypeHymnBooksSubtitle;

  /// No description provided for @syncTypeImportedHymnBooks.
  ///
  /// In en, this message translates to:
  /// **'Imported hymn book files'**
  String get syncTypeImportedHymnBooks;

  /// No description provided for @syncTypeImportedHymnBooksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Also copies books you imported from a file to your Google Drive, so your other devices can download them. Only sync books you have the right to copy.'**
  String get syncTypeImportedHymnBooksSubtitle;

  /// No description provided for @deleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your data'**
  String get deleteDataTitle;

  /// No description provided for @deleteDataEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove notes, lists and other data from this device or your Google Drive'**
  String get deleteDataEntrySubtitle;

  /// No description provided for @deleteDataWhat.
  ///
  /// In en, this message translates to:
  /// **'What to delete'**
  String get deleteDataWhat;

  /// No description provided for @deleteDataWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get deleteDataWhere;

  /// No description provided for @deleteDataHymnBooksHint.
  ///
  /// In en, this message translates to:
  /// **'Downloaded and imported books, and their synced files. Built-in books stay.'**
  String get deleteDataHymnBooksHint;

  /// No description provided for @deleteDataSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'On this device, settings go back to their defaults.'**
  String get deleteDataSettingsHint;

  /// No description provided for @deleteDataOnDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get deleteDataOnDevice;

  /// No description provided for @deleteDataOnDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get deleteDataOnDrive;

  /// No description provided for @deleteDataBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get deleteDataBoth;

  /// No description provided for @deleteDataOnDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Your Google Drive copy is kept. Syncing these items stops on this device, or the next sync would bring them back.'**
  String get deleteDataOnDeviceHint;

  /// No description provided for @deleteDataOnDriveHint.
  ///
  /// In en, this message translates to:
  /// **'This device keeps its data. Syncing these items stops on this device, or the next sync would upload them again.'**
  String get deleteDataOnDriveHint;

  /// No description provided for @deleteDataBothHint.
  ///
  /// In en, this message translates to:
  /// **'Deleted here and from your Google Drive. Other devices that still sync these items will upload their own copy again; delete them there too or turn their sync off.'**
  String get deleteDataBothHint;

  /// No description provided for @deleteDataSignedOutHint.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in, so only this device\'s data can be deleted.'**
  String get deleteDataSignedOutHint;

  /// No description provided for @deleteDataAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteDataAction;

  /// No description provided for @deleteDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this data?'**
  String get deleteDataConfirmTitle;

  /// No description provided for @deleteDataConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{items} will be deleted from: {place}. This can\'t be undone.'**
  String deleteDataConfirmBody(String items, String place);

  /// No description provided for @deleteDataDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get deleteDataDone;

  /// No description provided for @deleteDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete everything: {error}'**
  String deleteDataFailed(String error);

  /// No description provided for @hymnalFromOtherDevicesSection.
  ///
  /// In en, this message translates to:
  /// **'From your other devices'**
  String get hymnalFromOtherDevicesSection;

  /// No description provided for @hymnalImportedOnOtherDevice.
  ///
  /// In en, this message translates to:
  /// **'Imported on another device'**
  String get hymnalImportedOnOtherDevice;

  /// No description provided for @hymnalRemoveFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get hymnalRemoveFromList;

  /// No description provided for @syncNowAction.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNowAction;

  /// No description provided for @signOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutAction;

  /// No description provided for @noteStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Note storage'**
  String get noteStorageTitle;

  /// No description provided for @noteStorageCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating local note database size…'**
  String get noteStorageCalculating;

  /// No description provided for @noteStorageCounts.
  ///
  /// In en, this message translates to:
  /// **'{active} active • {deleted} deleted tombstones'**
  String noteStorageCounts(int active, int deleted);

  /// No description provided for @purgeDeletedNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete old deleted notes'**
  String get purgeDeletedNotesTitle;

  /// No description provided for @purgeDeletedNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes tombstones older than 30 days so storage stays tidy without deleting active notes.'**
  String get purgeDeletedNotesSubtitle;

  /// No description provided for @resetNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all saved notes'**
  String get resetNotesTitle;

  /// No description provided for @resetNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clears every note and highlight from this device.'**
  String get resetNotesSubtitle;

  /// No description provided for @exportNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Notes'**
  String get exportNotesTitle;

  /// No description provided for @exportNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save all notes and highlights as a SQLite backup file.'**
  String get exportNotesSubtitle;

  /// No description provided for @importNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Notes'**
  String get importNotesTitle;

  /// No description provided for @importNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Merge notes from a backup file. Never overwrites newer local edits.'**
  String get importNotesSubtitle;

  /// No description provided for @notAvailableInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Not available in the browser.'**
  String get notAvailableInBrowser;

  /// No description provided for @notesExportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Notes exported.'**
  String get notesExportedMessage;

  /// No description provided for @notesExportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String notesExportFailedMessage(Object error);

  /// No description provided for @notesImportAllUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Import finished — all {total} notes were already up to date.'**
  String notesImportAllUpToDate(int total);

  /// No description provided for @notesImportApplied.
  ///
  /// In en, this message translates to:
  /// **'Imported {applied} of {total} notes.'**
  String notesImportApplied(int applied, int total);

  /// No description provided for @notesImportAppliedWithUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Imported {applied} of {total} notes ({upToDate} already up to date).'**
  String notesImportAppliedWithUpToDate(int applied, int total, int upToDate);

  /// No description provided for @notesCleanupRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} old deleted notes.'**
  String notesCleanupRemoved(int count);

  /// No description provided for @notesCleanupNothing.
  ///
  /// In en, this message translates to:
  /// **'No old deleted notes needed cleanup yet.'**
  String get notesCleanupNothing;

  /// No description provided for @notesCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Cleanup failed: {error}'**
  String notesCleanupFailed(Object error);

  /// No description provided for @notesResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all notes?'**
  String get notesResetDialogTitle;

  /// No description provided for @notesResetDialogSignedIn.
  ///
  /// In en, this message translates to:
  /// **'This removes every saved note and highlight from this device only. Notes synced to Google Drive will download again on the next sync — sign out first to keep this device empty.'**
  String get notesResetDialogSignedIn;

  /// No description provided for @notesResetDialogLocal.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes every saved note and highlight on this device.'**
  String get notesResetDialogLocal;

  /// No description provided for @deleteAllAction.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAllAction;

  /// No description provided for @notesAllDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'All notes deleted from this device.'**
  String get notesAllDeletedMessage;

  /// No description provided for @notesResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset failed: {error}'**
  String notesResetFailed(Object error);

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get themeSoft;

  /// No description provided for @themeBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get themeBlack;

  /// No description provided for @themeWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get themeWhite;

  /// No description provided for @themeBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get themeBlue;

  /// No description provided for @themeRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get themeRed;

  /// No description provided for @bibleLoadErrorParse.
  ///
  /// In en, this message translates to:
  /// **'There was an error parsing the Bible file. Please try a different translation or contact support.'**
  String get bibleLoadErrorParse;

  /// No description provided for @bibleLoadErrorOpenForSession.
  ///
  /// In en, this message translates to:
  /// **'There was an error opening the Bible file for this session.'**
  String get bibleLoadErrorOpenForSession;

  /// No description provided for @bibleLoadErrorImport.
  ///
  /// In en, this message translates to:
  /// **'There was an error importing the Bible file. Please make sure the selected file is a valid XML Bible or exported SQLite translation database.'**
  String get bibleLoadErrorImport;

  /// No description provided for @bibleLoadErrorLoad.
  ///
  /// In en, this message translates to:
  /// **'There was an error loading the Bible. Please try a different translation or contact support.'**
  String get bibleLoadErrorLoad;

  /// No description provided for @readerSortAlphabeticallyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort alphabetically'**
  String get readerSortAlphabeticallyTooltip;

  /// No description provided for @readerSortCanonicalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show canonical order'**
  String get readerSortCanonicalTooltip;

  /// No description provided for @pickChapterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Pick a chapter.'**
  String get pickChapterPrompt;

  /// No description provided for @pickChapterOrVersePrompt.
  ///
  /// In en, this message translates to:
  /// **'Pick a chapter and optionally a verse.'**
  String get pickChapterOrVersePrompt;

  /// No description provided for @savedAnnotationsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved Annotation} other{Saved Annotations}}'**
  String savedAnnotationsTitle(int count);

  /// No description provided for @savedHighlightLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved highlight'**
  String get savedHighlightLabel;

  /// No description provided for @versesSelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse selected} other{{count} verses selected}}'**
  String versesSelectedLabel(int count);

  /// No description provided for @savedNoteBadge.
  ///
  /// In en, this message translates to:
  /// **'saved note'**
  String get savedNoteBadge;

  /// No description provided for @savedHighlightBadge.
  ///
  /// In en, this message translates to:
  /// **'saved highlight'**
  String get savedHighlightBadge;

  /// No description provided for @verseCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Verse copied.'**
  String get verseCopiedMessage;

  /// No description provided for @highlightSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Highlight saved.} other{Highlights saved for {count} verses.}}'**
  String highlightSavedMessage(int count);

  /// No description provided for @highlightRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Highlight removed.} other{Highlights removed.}}'**
  String highlightRemovedMessage(int count);

  /// No description provided for @introductionLabel.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introductionLabel;

  /// No description provided for @strongsLabel.
  ///
  /// In en, this message translates to:
  /// **'Strong\'s'**
  String get strongsLabel;

  /// No description provided for @strongsHebrew.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get strongsHebrew;

  /// No description provided for @strongsGreek.
  ///
  /// In en, this message translates to:
  /// **'Greek'**
  String get strongsGreek;

  /// No description provided for @strongsPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get strongsPronunciation;

  /// No description provided for @strongsOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get strongsOrigin;

  /// No description provided for @strongsDefinition.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get strongsDefinition;

  /// No description provided for @strongsKjvUsage.
  ///
  /// In en, this message translates to:
  /// **'KJV renderings'**
  String get strongsKjvUsage;

  /// No description provided for @strongsFindVerses.
  ///
  /// In en, this message translates to:
  /// **'Find all verses'**
  String get strongsFindVerses;

  /// No description provided for @strongsWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Strong\'s words'**
  String get strongsWordsTitle;

  /// No description provided for @strongsWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to look it up.'**
  String get strongsWordsHint;

  /// No description provided for @strongsLexiconCredit.
  ///
  /// In en, this message translates to:
  /// **'Strong\'s dictionary text (James Strong, 1890/1894) is in the public domain, prepared for digital use by OpenScriptures, David Troidl, David Instone-Brewer and Ulrik Petersen.'**
  String get strongsLexiconCredit;

  /// No description provided for @strongsNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No dictionary entry for {id}.'**
  String strongsNoEntry(String id);

  /// No description provided for @strongsConcordanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Verses with Strong {id}'**
  String strongsConcordanceTitle(String id);

  /// No description provided for @settingsBookNamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Book names'**
  String get settingsBookNamesTitle;

  /// No description provided for @settingsBookNamesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose where the names of the Bible books come from.'**
  String get settingsBookNamesSubtitle;

  /// No description provided for @bookNamesFromTranslation.
  ///
  /// In en, this message translates to:
  /// **'From the translation'**
  String get bookNamesFromTranslation;

  /// No description provided for @bookNamesAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get bookNamesAppLanguage;

  /// No description provided for @bookNamesBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get bookNamesBoth;

  /// No description provided for @noteDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Note Details'**
  String get noteDetailsTitle;

  /// No description provided for @highlightDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Highlight Details'**
  String get highlightDetailsTitle;

  /// No description provided for @openInReaderAction.
  ///
  /// In en, this message translates to:
  /// **'Open in Reader'**
  String get openInReaderAction;

  /// No description provided for @newNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'New Note'**
  String get newNoteTitle;

  /// No description provided for @editNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Note'**
  String get editNoteTitle;

  /// No description provided for @removeVerseDescription.
  ///
  /// In en, this message translates to:
  /// **'{reference} will be unlinked from this note.'**
  String removeVerseDescription(Object reference);

  /// No description provided for @translationNotInstalledOpeningIn.
  ///
  /// In en, this message translates to:
  /// **'\"{translation}\" is not installed. Opening in {fallback}.'**
  String translationNotInstalledOpeningIn(Object translation, Object fallback);

  /// No description provided for @translationNotInstalledOpeningCurrent.
  ///
  /// In en, this message translates to:
  /// **'\"{translation}\" is not installed. Opening in the current translation.'**
  String translationNotInstalledOpeningCurrent(Object translation);

  /// No description provided for @couldNotOpenReferenceMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to open reference.'**
  String get couldNotOpenReferenceMessage;

  /// No description provided for @notesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No saved notes or highlights yet. Select a verse in the reader to create one.'**
  String get notesEmptyMessage;

  /// No description provided for @notesNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'No notes match your search or filters.'**
  String get notesNoMatchMessage;

  /// No description provided for @clearFiltersAction.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFiltersAction;

  /// No description provided for @deleteNoteDescription.
  ///
  /// In en, this message translates to:
  /// **'This note and all its linked verses will be permanently removed.'**
  String get deleteNoteDescription;

  /// No description provided for @failedToDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete note.'**
  String get failedToDeleteNote;

  /// No description provided for @failedToLoadNotes.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notes: {error}'**
  String failedToLoadNotes(Object error);

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @searchNotesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get searchNotesTooltip;

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, tags, or a verse like John 3:16'**
  String get searchNotesHint;

  /// No description provided for @filterTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterTypeLabel;

  /// No description provided for @filterTranslationLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get filterTranslationLabel;

  /// No description provided for @filterTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get filterTagsLabel;

  /// No description provided for @downloadOnlyHttps.
  ///
  /// In en, this message translates to:
  /// **'Downloads must use https:// (got \"{scheme}://\").'**
  String downloadOnlyHttps(Object scheme);

  /// No description provided for @downloadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than the {limit} MB download limit.'**
  String downloadTooLarge(int limit);

  /// No description provided for @downloadExceededLimit.
  ///
  /// In en, this message translates to:
  /// **'The download exceeded the {limit} MB limit and was aborted.'**
  String downloadExceededLimit(int limit);

  /// No description provided for @downloadTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Timed out. Please check your internet connection and try again.'**
  String get downloadTimedOut;

  /// No description provided for @downloadRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'The request failed: {error}'**
  String downloadRequestFailed(Object error);

  /// No description provided for @downloadIntegrityFailed.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file failed its integrity check (SHA-256 mismatch). It may have been corrupted or tampered with — please try again.'**
  String get downloadIntegrityFailed;

  /// No description provided for @translationNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Translation {id} not found.'**
  String translationNotFoundMessage(Object id);

  /// No description provided for @onlyImportedCanBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Only imported translations can be deleted.'**
  String get onlyImportedCanBeDeleted;

  /// No description provided for @importedMustBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Imported translations must be deleted, not removed as downloads.'**
  String get importedMustBeDeleted;

  /// No description provided for @bundledCannotBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bundled translations cannot be removed.'**
  String get bundledCannotBeRemoved;

  /// No description provided for @importFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Selected Bible file does not exist.'**
  String get importFileMissing;

  /// No description provided for @importNoBooks.
  ///
  /// In en, this message translates to:
  /// **'The selected file did not contain any Bible books.'**
  String get importNoBooks;

  /// No description provided for @importInvalidAbbreviation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid abbreviation.'**
  String get importInvalidAbbreviation;

  /// No description provided for @importSqliteNoBooks.
  ///
  /// In en, this message translates to:
  /// **'The selected SQLite database did not contain any Bible books.'**
  String get importSqliteNoBooks;

  /// No description provided for @importAbbreviationExists.
  ///
  /// In en, this message translates to:
  /// **'A translation with the abbreviation {abbreviation} already exists.'**
  String importAbbreviationExists(Object abbreviation);

  /// No description provided for @archiveTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This ZIP file declares more uncompressed data than the app allows and was rejected.'**
  String get archiveTooLarge;

  /// No description provided for @archiveInvalid.
  ///
  /// In en, this message translates to:
  /// **'This ZIP file could not be opened. The archive appears to be invalid or corrupted.'**
  String get archiveInvalid;

  /// No description provided for @archiveNotText.
  ///
  /// In en, this message translates to:
  /// **'This file could not be decoded as Bible text.'**
  String get archiveNotText;

  /// No description provided for @archiveUsfmUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This ZIP contains USFM files, but USFM import is not connected yet. Please use a USFX ZIP or XML translation instead.'**
  String get archiveUsfmUnsupported;

  /// No description provided for @archiveNoXml.
  ///
  /// In en, this message translates to:
  /// **'This ZIP file did not contain a supported Bible XML file.'**
  String get archiveNoXml;

  /// No description provided for @noDownloadArtifactMessage.
  ///
  /// In en, this message translates to:
  /// **'No supported download is available for {name}.'**
  String noDownloadArtifactMessage(Object name);

  /// No description provided for @sessionReadUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Opening {name} for this session is not available yet. Download it first instead.'**
  String sessionReadUnavailableMessage(Object name);

  /// No description provided for @remoteNoBooksMessage.
  ///
  /// In en, this message translates to:
  /// **'The translation {name} did not contain any Bible books.'**
  String remoteNoBooksMessage(Object name);

  /// No description provided for @downloadedSqliteNoBooksMessage.
  ///
  /// In en, this message translates to:
  /// **'The downloaded translation {id} did not contain any Bible books.'**
  String downloadedSqliteNoBooksMessage(Object id);

  /// No description provided for @menuPrayerList.
  ///
  /// In en, this message translates to:
  /// **'Prayer List'**
  String get menuPrayerList;

  /// No description provided for @prayerRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from your prayer list'**
  String get prayerRemoved;

  /// No description provided for @prayerUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get prayerUndo;

  /// No description provided for @prayerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your prayer list is empty'**
  String get prayerEmptyTitle;

  /// No description provided for @verseOfDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse of the Day'**
  String get verseOfDayTitle;

  /// No description provided for @verseOfDayReadInContext.
  ///
  /// In en, this message translates to:
  /// **'Read in context'**
  String get verseOfDayReadInContext;

  /// No description provided for @verseOfDayCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy verse'**
  String get verseOfDayCopy;

  /// No description provided for @verseOfDayCopied.
  ///
  /// In en, this message translates to:
  /// **'Verse copied'**
  String get verseOfDayCopied;

  /// No description provided for @verseOfDayLoadError.
  ///
  /// In en, this message translates to:
  /// **'Today\'s verse could not be loaded. Please try again.'**
  String get verseOfDayLoadError;

  /// No description provided for @verseOfDayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Today\'s verse is not available right now.'**
  String get verseOfDayUnavailable;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeContinueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get homeContinueReading;

  /// No description provided for @verseOfDayShare.
  ///
  /// In en, this message translates to:
  /// **'Share verse'**
  String get verseOfDayShare;

  /// No description provided for @verseOfDayPreviousDays.
  ///
  /// In en, this message translates to:
  /// **'Previous days'**
  String get verseOfDayPreviousDays;

  /// No description provided for @verseOfDayPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get verseOfDayPreviousDay;

  /// No description provided for @verseOfDayNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get verseOfDayNextDay;

  /// No description provided for @verseOfDayPickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get verseOfDayPickDate;

  /// No description provided for @verseOfDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get verseOfDayToday;

  /// No description provided for @verseOfDayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get verseOfDayYesterday;

  /// No description provided for @verseOfDayDayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This day\'s verse is not available.'**
  String get verseOfDayDayUnavailable;

  /// No description provided for @prayerEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the people, events and requests you want to remember in prayer. Swipe a prayer left to remove it.'**
  String get prayerEmptyMessage;

  /// No description provided for @prayerTabPraying.
  ///
  /// In en, this message translates to:
  /// **'Praying ({count})'**
  String prayerTabPraying(int count);

  /// No description provided for @prayerTabAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered ({count})'**
  String prayerTabAnswered(int count);

  /// No description provided for @prayerAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add prayer'**
  String get prayerAddAction;

  /// No description provided for @prayerStartPrayingTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to pray'**
  String get prayerStartPrayingTitle;

  /// No description provided for @prayerStartPraying.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get prayerStartPraying;

  /// No description provided for @prayerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 prayer} other{{count} prayers}}'**
  String prayerCount(int count);

  /// No description provided for @prayerAnsweredOn.
  ///
  /// In en, this message translates to:
  /// **'Answered {date}'**
  String prayerAnsweredOn(String date);

  /// No description provided for @prayerAnsweredEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No answered prayers yet'**
  String get prayerAnsweredEmptyTitle;

  /// No description provided for @prayerAnsweredEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When a prayer is answered, mark it as answered and it moves here: a record of God\'s faithfulness.'**
  String get prayerAnsweredEmptyMessage;

  /// No description provided for @prayerNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New prayer'**
  String get prayerNewTitle;

  /// No description provided for @prayerEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayerEditTitle;

  /// No description provided for @prayerNotFound.
  ///
  /// In en, this message translates to:
  /// **'This prayer was removed.'**
  String get prayerNotFound;

  /// No description provided for @prayerTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayerTitleLabel;

  /// No description provided for @prayerTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Who or what are you praying for?'**
  String get prayerTitleHint;

  /// No description provided for @prayerDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get prayerDetailsLabel;

  /// No description provided for @prayerDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Anything you want to remember (optional)'**
  String get prayerDetailsHint;

  /// No description provided for @prayerVerseAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a verse'**
  String get prayerVerseAdd;

  /// No description provided for @prayerVerseRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove verse'**
  String get prayerVerseRemove;

  /// No description provided for @prayerVerseShow.
  ///
  /// In en, this message translates to:
  /// **'Read this passage'**
  String get prayerVerseShow;

  /// No description provided for @prayerVerseChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get prayerVerseChange;

  /// No description provided for @prayerBackToPrayer.
  ///
  /// In en, this message translates to:
  /// **'Back to prayer'**
  String get prayerBackToPrayer;

  /// No description provided for @prayerMarkAnswered.
  ///
  /// In en, this message translates to:
  /// **'Mark as answered'**
  String get prayerMarkAnswered;

  /// No description provided for @prayerMoveBack.
  ///
  /// In en, this message translates to:
  /// **'Move back to praying'**
  String get prayerMoveBack;

  /// No description provided for @prayerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete prayer'**
  String get prayerDelete;

  /// No description provided for @prayerAnswerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit answer'**
  String get prayerAnswerEdit;

  /// No description provided for @prayerAnswerDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'How was it answered?'**
  String get prayerAnswerDialogTitle;

  /// No description provided for @prayerAnswerDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get prayerAnswerDialogHint;

  /// No description provided for @prayerDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get prayerDiscardTitle;

  /// No description provided for @prayerDiscardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get prayerDiscardAction;

  /// No description provided for @prayerKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get prayerKeepEditing;

  /// No description provided for @prayerProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String prayerProgress(int current, int total);

  /// No description provided for @prayerAmen.
  ///
  /// In en, this message translates to:
  /// **'Amen'**
  String get prayerAmen;

  /// No description provided for @prayerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get prayerNext;

  /// No description provided for @prayerAnsweredAction.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get prayerAnsweredAction;

  /// No description provided for @prayerSessionNone.
  ///
  /// In en, this message translates to:
  /// **'Come back whenever you are ready to pray.'**
  String get prayerSessionNone;

  /// No description provided for @prayerSessionDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You prayed for 1 prayer.} other{You prayed for {count} prayers.}}'**
  String prayerSessionDone(int count);

  /// No description provided for @prayerSessionClose.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get prayerSessionClose;

  /// No description provided for @prayerReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get prayerReminderTitle;

  /// No description provided for @prayerReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A notification each day to pray'**
  String get prayerReminderSubtitle;

  /// No description provided for @prayerReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get prayerReminderTime;

  /// No description provided for @prayerReminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for From Gravel Hill Bible. Allow them in your device settings to get the reminder.'**
  String get prayerReminderDenied;

  /// No description provided for @prayerReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to pray'**
  String get prayerReminderNotificationTitle;

  /// No description provided for @prayerReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Take a moment with your prayer list.'**
  String get prayerReminderNotificationBody;

  /// No description provided for @prayerSelectionAction.
  ///
  /// In en, this message translates to:
  /// **'Pray'**
  String get prayerSelectionAction;

  /// No description provided for @menuVersesOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Verse of the Day'**
  String get menuVersesOfTheDay;

  /// No description provided for @menuHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuHelp;

  /// No description provided for @menuDonate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get menuDonate;

  /// No description provided for @menuGitHubRepository.
  ///
  /// In en, this message translates to:
  /// **'GitHub Repository'**
  String get menuGitHubRepository;

  /// No description provided for @comingSoonFeatureFallback.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get comingSoonFeatureFallback;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} is not built yet.'**
  String comingSoonTitle(Object title);

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This menu entry is now routed intentionally instead of pointing to a missing screen.'**
  String get comingSoonBody;

  /// No description provided for @otherPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Other Page'**
  String get otherPageTitle;

  /// No description provided for @otherPageBody.
  ///
  /// In en, this message translates to:
  /// **'This page is not part of the bottom tabs'**
  String get otherPageBody;

  /// No description provided for @downloadHttpError.
  ///
  /// In en, this message translates to:
  /// **'The server responded with an error (HTTP {code}).'**
  String downloadHttpError(int code);

  /// No description provided for @downloadConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Please check your internet connection and try again.'**
  String get downloadConnectionFailed;

  /// No description provided for @syncReconnectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Sync now to reconnect Google Drive.'**
  String get syncReconnectHint;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsOfServiceTitle;

  /// No description provided for @webSyncIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your notes safe?'**
  String get webSyncIntroTitle;

  /// No description provided for @webSyncIntroWhy.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to back up your notes and highlights and keep them the same on all your devices. In the web app this matters most: notes are stored in this browser, so clearing its browsing data would delete them.'**
  String get webSyncIntroWhy;

  /// No description provided for @webSyncIntroPrivacy.
  ///
  /// In en, this message translates to:
  /// **'They are saved only in a private app folder in your own Google Drive. The app can\'t see your other files, and there is no From Gravel Hill Bible server.'**
  String get webSyncIntroPrivacy;

  /// No description provided for @webSyncIntroLater.
  ///
  /// In en, this message translates to:
  /// **'You can turn this on any time in Settings → Sync.'**
  String get webSyncIntroLater;

  /// No description provided for @notNowAction.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNowAction;

  /// No description provided for @syncSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}. Your notes will sync.'**
  String syncSignedInAs(Object email);

  /// No description provided for @prayerBackupExport.
  ///
  /// In en, this message translates to:
  /// **'Export prayer list'**
  String get prayerBackupExport;

  /// No description provided for @prayerBackupImport.
  ///
  /// In en, this message translates to:
  /// **'Import prayer list'**
  String get prayerBackupImport;

  /// No description provided for @prayerBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Save your prayer list to a file, or add names from a file. A text file with one name per line also works.'**
  String get prayerBackupHint;

  /// No description provided for @prayerBackupSubject.
  ///
  /// In en, this message translates to:
  /// **'Prayer list'**
  String get prayerBackupSubject;

  /// No description provided for @prayerBackupExported.
  ///
  /// In en, this message translates to:
  /// **'Prayer list exported.'**
  String get prayerBackupExported;

  /// No description provided for @prayerBackupEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your prayer list is empty, so there is nothing to export.'**
  String get prayerBackupEmpty;

  /// No description provided for @prayerBackupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String prayerBackupExportFailed(Object error);

  /// No description provided for @prayerBackupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a prayer list. Use a file exported from this app, or a text file with one name per line.'**
  String get prayerBackupInvalid;

  /// No description provided for @prayerBackupImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String prayerBackupImportFailed(Object error);

  /// No description provided for @prayerBackupImportApplied.
  ///
  /// In en, this message translates to:
  /// **'Imported {applied} of {total} entries.'**
  String prayerBackupImportApplied(int applied, int total);

  /// No description provided for @prayerBackupImportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing new: all {total} entries are already on your list.'**
  String prayerBackupImportNothing(int total);

  /// No description provided for @addToNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Add to Note'**
  String get addToNoteAction;

  /// No description provided for @addToNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to an existing note'**
  String get addToNoteTooltip;

  /// No description provided for @addToNoteCardAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addToNoteCardAction;

  /// No description provided for @alreadyInNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get alreadyInNoteLabel;

  /// No description provided for @addedToNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Verse added to note.} other{{count} verses added to note.}}'**
  String addedToNoteMessage(int count);

  /// No description provided for @alreadyInNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'Already in this note.'**
  String get alreadyInNoteMessage;

  /// No description provided for @addToNoteEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Use Note to start one.'**
  String get addToNoteEmptyMessage;

  /// No description provided for @addToNoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add to the note. Please try again.'**
  String get addToNoteFailed;

  /// No description provided for @menuMemoryGame.
  ///
  /// In en, this message translates to:
  /// **'Memory Game'**
  String get menuMemoryGame;

  /// No description provided for @syncTypeMemoryVerses.
  ///
  /// In en, this message translates to:
  /// **'Memory verses'**
  String get syncTypeMemoryVerses;

  /// No description provided for @syncTypeMemoryVersesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verses you are memorizing, with tags, progress and streak'**
  String get syncTypeMemoryVersesSubtitle;

  /// No description provided for @deleteDataMemoryVersesHint.
  ///
  /// In en, this message translates to:
  /// **'Includes game progress and your streak'**
  String get deleteDataMemoryVersesHint;

  /// No description provided for @memorizeAction.
  ///
  /// In en, this message translates to:
  /// **'Memorize'**
  String get memorizeAction;

  /// No description provided for @memoryVerseLimit.
  ///
  /// In en, this message translates to:
  /// **'A memory verse can hold up to {count} verses'**
  String memoryVerseLimit(int count);

  /// No description provided for @memoryOneBookOnly.
  ///
  /// In en, this message translates to:
  /// **'Choose verses from one book to memorize'**
  String get memoryOneBookOnly;

  /// No description provided for @memoryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add memory verse'**
  String get memoryAddTitle;

  /// No description provided for @memoryChoosePassage.
  ///
  /// In en, this message translates to:
  /// **'Choose a verse'**
  String get memoryChoosePassage;

  /// No description provided for @memoryThroughVerse.
  ///
  /// In en, this message translates to:
  /// **'Through verse'**
  String get memoryThroughVerse;

  /// No description provided for @memoryWhichVerses.
  ///
  /// In en, this message translates to:
  /// **'Which verses?'**
  String get memoryWhichVerses;

  /// No description provided for @memoryTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get memoryTagsLabel;

  /// No description provided for @memoryTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Add a tag, like Comfort or Psalms'**
  String get memoryTagsHint;

  /// No description provided for @memoryTextUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This passage isn’t in a Bible on this device.'**
  String get memoryTextUnavailable;

  /// No description provided for @memoryAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'Added to Memory Game'**
  String get memoryAddedMessage;

  /// No description provided for @memoryAlreadySavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Already in Memory Game'**
  String get memoryAlreadySavedMessage;

  /// No description provided for @memoryOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get memoryOpenAction;

  /// No description provided for @memoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No memory verses yet'**
  String get memoryEmptyTitle;

  /// No description provided for @memoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Select verses in the Bible and tap Memorize, or add one here.'**
  String get memoryEmptyMessage;

  /// No description provided for @memoryAddVerseAction.
  ///
  /// In en, this message translates to:
  /// **'Add verse'**
  String get memoryAddVerseAction;

  /// No description provided for @memoryPlayAction.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get memoryPlayAction;

  /// No description provided for @memoryAllTags.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get memoryAllTags;

  /// No description provided for @memoryDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing due for review} =1{1 verse to review} other{{count} verses to review}}'**
  String memoryDueCount(int count);

  /// No description provided for @memoryNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new verse} other{{count} new verses}}'**
  String memoryNewCount(int count);

  /// No description provided for @memoryStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day streak} other{{count} day streak}}'**
  String memoryStreakDays(int count);

  /// No description provided for @memoryXpToday.
  ///
  /// In en, this message translates to:
  /// **'{xp} / {goal} XP today'**
  String memoryXpToday(int xp, int goal);

  /// No description provided for @memoryMasteredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} memorized'**
  String memoryMasteredCount(int count);

  /// No description provided for @memoryModeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get memoryModeMixed;

  /// No description provided for @memoryModeFillBlanks.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blanks'**
  String get memoryModeFillBlanks;

  /// No description provided for @memoryModeWordOrder.
  ///
  /// In en, this message translates to:
  /// **'Word order'**
  String get memoryModeWordOrder;

  /// No description provided for @memoryModeTypeIt.
  ///
  /// In en, this message translates to:
  /// **'Type it'**
  String get memoryModeTypeIt;

  /// No description provided for @memoryStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get memoryStatusNew;

  /// No description provided for @memoryStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Review today'**
  String get memoryStatusDue;

  /// No description provided for @memoryStatusDueIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review tomorrow} other{Review in {count} days}}'**
  String memoryStatusDueIn(int count);

  /// No description provided for @memoryLevelSemantics.
  ///
  /// In en, this message translates to:
  /// **'Level {level} of {max}'**
  String memoryLevelSemantics(int level, int max);

  /// No description provided for @memoryRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Memory verse removed'**
  String get memoryRemovedMessage;

  /// No description provided for @memorySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Game settings'**
  String get memorySettingsTitle;

  /// No description provided for @memoryDailyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get memoryDailyGoalLabel;

  /// No description provided for @memoryXpAmount.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String memoryXpAmount(int xp);

  /// No description provided for @memoryHeartsLabel.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get memoryHeartsLabel;

  /// No description provided for @memoryHeartsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Each mistake costs a heart; the game ends when they run out'**
  String get memoryHeartsSubtitle;

  /// No description provided for @memoryNoVersesForTags.
  ///
  /// In en, this message translates to:
  /// **'No memory verses with these tags'**
  String get memoryNoVersesForTags;

  /// No description provided for @memoryPractiseVerseAction.
  ///
  /// In en, this message translates to:
  /// **'Practise this verse'**
  String get memoryPractiseVerseAction;

  /// No description provided for @memoryPlayedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not played yet} =1{Played once} other{Played {count} times}}'**
  String memoryPlayedTimes(int count);

  /// No description provided for @memoryLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Read it through'**
  String get memoryLearnTitle;

  /// No description provided for @memoryLearnHint.
  ///
  /// In en, this message translates to:
  /// **'Read the verse aloud, then continue.'**
  String get memoryLearnHint;

  /// No description provided for @memoryFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blanks'**
  String get memoryFillTitle;

  /// No description provided for @memoryOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Put the words in order'**
  String get memoryOrderTitle;

  /// No description provided for @memoryTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type the first letter of each word'**
  String get memoryTypeTitle;

  /// No description provided for @memoryPartOf.
  ///
  /// In en, this message translates to:
  /// **'Part {index} of {count}'**
  String memoryPartOf(int index, int count);

  /// No description provided for @memoryContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get memoryContinue;

  /// No description provided for @memoryPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect!'**
  String get memoryPerfect;

  /// No description provided for @memoryWellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done'**
  String get memoryWellDone;

  /// No description provided for @memoryMistakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mistake} other{{count} mistakes}}'**
  String memoryMistakes(int count);

  /// No description provided for @memoryOutOfHeartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of hearts'**
  String get memoryOutOfHeartsTitle;

  /// No description provided for @memoryOutOfHeartsMessage.
  ///
  /// In en, this message translates to:
  /// **'Read the verse once more, then try again.'**
  String get memoryOutOfHeartsMessage;

  /// No description provided for @memoryTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get memoryTryAgain;

  /// No description provided for @memoryDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get memoryDone;

  /// No description provided for @memorySessionCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Game complete!'**
  String get memorySessionCompleteTitle;

  /// No description provided for @memoryXpEarned.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String memoryXpEarned(int xp);

  /// No description provided for @memoryAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% right'**
  String memoryAccuracy(int percent);

  /// No description provided for @memoryLeveledUp.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse leveled up} other{{count} verses leveled up}}'**
  String memoryLeveledUp(int count);

  /// No description provided for @memoryGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached!'**
  String get memoryGoalReached;

  /// No description provided for @memoryQuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit this game?'**
  String get memoryQuitTitle;

  /// No description provided for @memoryQuitMessage.
  ///
  /// In en, this message translates to:
  /// **'The XP you earned so far is kept.'**
  String get memoryQuitMessage;

  /// No description provided for @memoryQuitAction.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get memoryQuitAction;

  /// No description provided for @memoryKeepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get memoryKeepPlaying;

  /// No description provided for @memoryHeartsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 heart left} other{{count} hearts left}}'**
  String memoryHeartsLeft(int count);

  /// No description provided for @memoryTypeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'First letter of the next word'**
  String get memoryTypeFieldLabel;

  /// No description provided for @memoryBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get memoryBlank;

  /// No description provided for @memoryCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get memoryCorrect;

  /// No description provided for @memoryNotQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get memoryNotQuite;

  /// No description provided for @memoryNothingToPlay.
  ///
  /// In en, this message translates to:
  /// **'There are no verses to play here yet.'**
  String get memoryNothingToPlay;

  /// No description provided for @memoryUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get memoryUndo;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
