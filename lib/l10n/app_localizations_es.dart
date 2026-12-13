// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get home => 'Inicio';

  @override
  String get bible => 'Biblia';

  @override
  String get about => 'Acerca de';

  @override
  String get settings => 'Configuración';

  @override
  String get aboutDescription => 'From Gravel Hill Bible es un lector de la Biblia gratuito con notas, resaltados, lista de oración, versículo del día, vista dividida y sincronización opcional de tus notas y ajustes con Google Drive. Es creado y mantenido por From Gravel Hill Enterprises (https://fromgravelhill.ca/) y se basa en Basic Bible, la aplicación de código abierto creada por PopGTN.';

  @override
  String get language => 'Idioma';

  @override
  String get theme => 'Tema';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get french => 'Francés';

  @override
  String get german => 'Alemán';

  @override
  String get menu => 'Extras';

  @override
  String get readerFootnotesTooltip => 'Ver notas al pie y referencias';

  @override
  String get readerNotesTooltip => 'Ver notas personales';

  @override
  String get savedNoteLabel => 'Nota guardada';

  @override
  String get savedNotesLabel => 'Notas guardadas';

  @override
  String get openAction => 'Abrir';

  @override
  String get editAction => 'Editar';

  @override
  String get versionsTitle => 'Versiones';

  @override
  String get searchTranslationsTooltip => 'Buscar traducciones';

  @override
  String get importBibleFileAction => 'Importar archivo de la Biblia';

  @override
  String get clearTranslationCacheAction => 'Borrar caché de traducciones';

  @override
  String get clearTranslationCacheTitle => '¿Borrar caché de traducciones?';

  @override
  String get clearTranslationCacheDescription => 'Esto elimina del almacenamiento local de la app los archivos de traducciones descargadas, las copias de fuentes importadas y las entradas obsoletas del registro de traducciones. Las traducciones incluidas seguirán disponibles.';

  @override
  String get clearCacheAction => 'Borrar caché';

  @override
  String get clearedTranslationCacheMessage => 'Caché de traducciones borrada.';

  @override
  String couldNotClearTranslationCache(Object error) {
    return 'No se pudo borrar la caché de traducciones: $error';
  }

  @override
  String get translationsFileTypeLabel => 'Archivos de la Biblia';

  @override
  String unableToLoadTranslations(Object error) {
    return 'No se pudieron cargar las traducciones: $error';
  }

  @override
  String couldNotSwitchTranslation(Object error) {
    return 'No se pudo cambiar de traducción: $error';
  }

  @override
  String importedTranslationMessage(Object name) {
    return '$name importada.';
  }

  @override
  String importFailedMessage(Object error) {
    return 'La importación falló: $error';
  }

  @override
  String deleteTranslationTitle(Object name) {
    return '¿Eliminar $name?';
  }

  @override
  String get deleteImportedTranslationDescription => 'Esto elimina la Biblia importada de la biblioteca y la caché de la app. El archivo original del disco no se eliminará.';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String deletedTranslationMessage(Object name) {
    return '$name eliminada.';
  }

  @override
  String couldNotDeleteTranslation(Object error) {
    return 'No se pudo eliminar la traducción: $error';
  }

  @override
  String removeDownloadedTranslationTitle(Object name) {
    return '¿Quitar la descarga de $name?';
  }

  @override
  String get removeDownloadedTranslationDescription => 'Esto elimina la Biblia descargada del almacenamiento local de la app. Seguirá en la biblioteca como opción descargable para que puedas volver a descargarla más tarde.';

  @override
  String get removeAction => 'Quitar';

  @override
  String removedLocalDownloadMessage(Object name) {
    return 'Se quitó la descarga local de $name.';
  }

  @override
  String couldNotRemoveDownload(Object error) {
    return 'No se pudo quitar la descarga: $error';
  }

  @override
  String get moreActionsTooltip => 'Más acciones';

  @override
  String get deleteImportAction => 'Eliminar importación';

  @override
  String get removeDownloadAction => 'Quitar descarga';

  @override
  String get availableOfflineTooltip => 'Disponible sin conexión';

  @override
  String get downloadTranslationTooltip => 'Descargar traducción';

  @override
  String get audioOptionsTooltip => 'Opciones de audio';

  @override
  String get bundledTranslationSource => 'Incluida';

  @override
  String get downloadedTranslationSource => 'Descargada';

  @override
  String get downloadableTranslationSource => 'Descargable';

  @override
  String get importedTranslationSource => 'Importada';

  @override
  String get importBibleTitle => 'Importar Biblia';

  @override
  String unableToPrepareImport(Object error) {
    return 'No se pudo preparar la importación: $error';
  }

  @override
  String get translationDetailsTitle => 'Detalles de la traducción';

  @override
  String get translationDetailsDescription => 'Define el nombre, la abreviatura, el código de idioma y la descripción antes de guardar la importación.';

  @override
  String get translationNameLabel => 'Nombre';

  @override
  String get translationNameHint => 'World English Bible';

  @override
  String get translationNameRequired => 'Introduce un nombre para la traducción.';

  @override
  String get translationAbbreviationLabel => 'Abreviatura';

  @override
  String get translationAbbreviationHint => 'WEB';

  @override
  String get translationAbbreviationHelp => 'Se usa igual que las abreviaturas incluidas, como KJV y ASV.';

  @override
  String get translationAbbreviationRequired => 'Introduce una abreviatura.';

  @override
  String get translationAbbreviationTaken => 'Esa abreviatura ya está en uso.';

  @override
  String get translationLanguageCodeLabel => 'Código de idioma';

  @override
  String get translationLanguageCodeHint => 'es';

  @override
  String get translationLanguageCodeHelp => 'Usa un código corto como en, es, fr o de.';

  @override
  String get translationLanguageCodeRequired => 'Introduce un código de idioma.';

  @override
  String get translationDescriptionLabel => 'Descripción';

  @override
  String get translationDescriptionHint => 'Importada de my_local_bible.xml o my_translation.sqlite';

  @override
  String get importingAction => 'Importando...';

  @override
  String get importTranslationAction => 'Importar traducción';

  @override
  String detectedFormatLabel(Object format) {
    return 'Formato detectado: $format';
  }

  @override
  String booksFoundLabel(int count) {
    return 'Libros encontrados: $count';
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
  String get languageFilterLabel => 'Idioma';

  @override
  String get allLanguagesOption => 'Todos los idiomas';

  @override
  String get selectLanguageTitle => 'Seleccionar idioma';

  @override
  String get readerFontTitle => 'Fuente';

  @override
  String get readerFontSystemDefault => 'Predeterminada del sistema';

  @override
  String get readerFontSectionDefault => 'Predeterminada';

  @override
  String get readerFontSectionBundled => 'Incluidas en la app';

  @override
  String get readerFontSectionImported => 'Tus fuentes';

  @override
  String get readerFontSectionInstalled => 'Instaladas en este dispositivo';

  @override
  String get readerFontImportAction => 'Importar un archivo de fuente';

  @override
  String get readerFontImportHint => 'Elige un archivo .ttf u .otf';

  @override
  String get readerFontFileTypeLabel => 'Fuentes';

  @override
  String get readerFontRemoveTooltip => 'Quitar fuente';

  @override
  String readerFontRemoveTitle(Object fontName) {
    return '¿Quitar $fontName?';
  }

  @override
  String get readerFontRemoveDescription => 'El archivo de fuente importado se eliminará de este dispositivo.';

  @override
  String get readerFontSearchHint => 'Buscar fuentes instaladas';

  @override
  String get readerFontNoInstalled => 'No se encontraron fuentes instaladas.';

  @override
  String readerFontNoMatches(Object query) {
    return 'Ninguna fuente coincide con «$query».';
  }

  @override
  String get readerFontScanUnsupported => 'Las fuentes instaladas no se pueden listar en esta plataforma';

  @override
  String get readerFontScanUnsupportedHint => 'Importa un archivo de fuente en su lugar.';

  @override
  String readerFontImported(Object fontName) {
    return 'Se importó $fontName.';
  }

  @override
  String readerFontLoadFailed(Object fontName) {
    return 'No se pudo cargar $fontName.';
  }

  @override
  String get readerFontUnsupportedType => 'Solo se pueden importar archivos de fuente .ttf y .otf.';

  @override
  String get readerFontNotAFont => 'Ese archivo no parece ser una fuente válida.';

  @override
  String get readerFontUnloadable => 'No se pudo cargar ese archivo de fuente.';

  @override
  String get readerFontImportFailed => 'No se pudo importar esa fuente.';

  @override
  String readerFontDeleteFailed(Object fontName) {
    return 'No se pudo quitar $fontName.';
  }

  @override
  String get readerFontPreviewSample => 'En el principio creó Dios los cielos y la tierra.';

  @override
  String get readerDecreaseTextSize => 'Reducir texto';

  @override
  String get readerIncreaseTextSize => 'Aumentar texto';

  @override
  String get readerLineSpacingTitle => 'Interlineado';

  @override
  String get readerLineSpacingCompact => 'Compacto';

  @override
  String get readerLineSpacingNormal => 'Normal';

  @override
  String get readerLineSpacingRelaxed => 'Amplio';

  @override
  String get readerLineSpacingLoose => 'Extra';

  @override
  String get translationAboutAction => 'Acerca de esta traducción';

  @override
  String get translationRightsLicenseLabel => 'Licencia';

  @override
  String get translationRightsNoticeLabel => 'Aviso de derechos de autor';

  @override
  String get translationRightsPermissionsLabel => 'Permisos';

  @override
  String get translationRightsPublicDomain => 'Dominio público';

  @override
  String get translationRightsViewLicense => 'Ver licencia';

  @override
  String get translationRightsSourceLabel => 'Fuente oficial';

  @override
  String get translationRightsNotesAction => 'Notas de licencia completas';

  @override
  String get translationRightsDownloadNotPermitted => 'El titular de los derechos no permite descargar esta traducción en la aplicación.';

  @override
  String get translationRightsUnknown => 'No hay información de derechos de autor ni de licencia para esta traducción.';

  @override
  String get translationRightsUnknownImported => 'Importaste esta traducción desde un archivo, por lo que la aplicación no tiene información de derechos de autor ni de licencia. Asegúrate de tener derecho a usarla.';

  @override
  String get searchBibleHint => 'Buscar en la Biblia';

  @override
  String get clearAction => 'Borrar';

  @override
  String get searchTypePrompt => 'Escribe una palabra o frase para buscar.';

  @override
  String searchFailed(Object error) {
    return 'La búsqueda falló: $error';
  }

  @override
  String get searchNoResults => 'No se encontraron versículos.';

  @override
  String searchResultsCapped(int limit) {
    return 'Se muestran los primeros $limit versículos. Añade palabras para acotar la búsqueda.';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos',
      one: '1 versículo',
    );
    return '$_temp0';
  }

  @override
  String get searchScopeAll => 'Toda la Biblia';

  @override
  String get searchScopeOldTestament => 'Antiguo Testamento';

  @override
  String get searchScopeNewTestament => 'Nuevo Testamento';

  @override
  String get searchScopeCurrentBook => 'Este libro';

  @override
  String get searchScopeCurrentChapter => 'Este capítulo';

  @override
  String get splitViewTooltip => 'Vista dividida';

  @override
  String get closeSplitViewTooltip => 'Cerrar vista dividida';

  @override
  String get paneTranslationTooltip => 'Traducción para este panel';

  @override
  String couldNotLoadTranslation(Object error) {
    return 'No se pudo cargar esta traducción: $error';
  }

  @override
  String get chapterNotFound => 'Capítulo no encontrado';

  @override
  String get noteDateFieldModified => 'Última modificación';

  @override
  String get noteDateFieldCreated => 'Creación';

  @override
  String get noteDateRangeAny => 'Cualquier fecha';

  @override
  String get noteDateRangeToday => 'Hoy';

  @override
  String get noteDateRangePastWeek => 'Última semana';

  @override
  String get noteDateRangePastMonth => 'Último mes';

  @override
  String get noteDateRangePastYear => 'Último año';

  @override
  String get noteTypeNote => 'Nota';

  @override
  String get noteTypeHighlightOnly => 'Solo resaltado';

  @override
  String get notesDateButton => 'Fecha';

  @override
  String get notesDateButtonCreated => 'Fecha: creación';

  @override
  String notesDateCreatedRange(Object range) {
    return 'Creación: $range';
  }

  @override
  String get notesDateShowSection => 'Mostrar';

  @override
  String get notesDateSortSection => 'Por fecha (más recientes primero)';

  @override
  String get linkedVersesTitle => 'Versículos vinculados';

  @override
  String get showLessAction => 'Mostrar menos';

  @override
  String showAllCountAction(int count) {
    return 'Mostrar todo (+$count)';
  }

  @override
  String get readFrontMatterAction => 'Leer';

  @override
  String get boldWordsOfJesusTitle => 'Palabras de Jesús en negrita';

  @override
  String get boldWordsOfJesusSubtitle => 'Muestra las palabras de Jesús en negrita además de en rojo. Desactivado por defecto, como en la mayoría de las Biblias con letra roja.';

  @override
  String get openSourceLicensesTitle => 'Licencias de código abierto';

  @override
  String get openSourceLicensesSubtitle => 'Bibliotecas y código que usa esta app';

  @override
  String get exportTranslationHelp => 'Exporta el archivo SQLite de una traducción guardada en este dispositivo. Descarga una traducción desde Traducciones para exportarla.';

  @override
  String get noDownloadedTranslationsToExport => 'No hay traducciones descargadas para exportar.';

  @override
  String get downloadNotificationChannelName => 'Descargas de la Biblia';

  @override
  String get downloadNotificationChannelDescription => 'Progreso de las descargas de traducciones de la Biblia';

  @override
  String get downloadNotificationStarting => 'Iniciando…';

  @override
  String get downloadNotificationInstalling => 'Instalando…';

  @override
  String downloadNotificationProgressTitle(Object name) {
    return 'Descargando $name';
  }

  @override
  String downloadNotificationDoneTitle(Object name) {
    return '$name descargada';
  }

  @override
  String get downloadNotificationDoneBody => 'Lista para leer sin conexión.';

  @override
  String get downloadNotificationFailedTitle => 'La descarga falló';

  @override
  String downloadNotificationFailedBody(Object name) {
    return 'No se pudo descargar $name.';
  }

  @override
  String get playAudioTooltip => 'Reproducir audio';

  @override
  String get splitFollowMainTitle => 'Abrir la vista dividida en el capítulo actual';

  @override
  String get splitFollowMainSubtitle => 'Cada vez que se abre la vista dividida, el segundo panel empieza en el capítulo del lector principal. Desactivado por defecto: el panel se queda donde lo dejaste hasta que se reinicie la app.';

  @override
  String get searchTooltip => 'Buscar';

  @override
  String get readerOptionsTooltip => 'Opciones de lectura';

  @override
  String get relatedContentAction => 'Contenido relacionado';

  @override
  String get fontsAndSettingsAction => 'Fuentes y ajustes';

  @override
  String get continuousScrollingTitle => 'Desplazamiento continuo';

  @override
  String get documentModeTitle => 'Modo documento';

  @override
  String get showNotesAcrossTranslationsTitle => 'Mostrar notas en otras traducciones';

  @override
  String get allSettingsAction => 'Todos los ajustes';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get addNoteAction => 'Añadir nota';

  @override
  String get viewAction => 'Ver';

  @override
  String get crossReferencesTitle => 'Referencias cruzadas';

  @override
  String get noCrossReferences => 'No hay referencias cruzadas para este versículo.';

  @override
  String couldNotParseReference(Object label) {
    return 'No se pudo interpretar la referencia: $label';
  }

  @override
  String get currentTranslationLabel => 'Traducción actual';

  @override
  String get backToDetailsAction => 'Volver a los detalles';

  @override
  String get backToNoteAction => 'Volver a la nota';

  @override
  String readerErrorMessage(Object error) {
    return 'Error: $error';
  }

  @override
  String failedToLoadBible(Object error) {
    return 'No se pudo cargar la Biblia: $error';
  }

  @override
  String get shareTextCopied => 'Copiado, con un enlace a estos versículos.';

  @override
  String get highlightAction => 'Resaltar';

  @override
  String get noteAction => 'Nota';

  @override
  String get copyAction => 'Copiar';

  @override
  String get shareAction => 'Compartir';

  @override
  String get noteHighlightsEditedFromNote => 'Los resaltados de notas se editan desde la propia nota.';

  @override
  String get previewUnavailable => 'Vista previa no disponible para esta referencia.';

  @override
  String get openInBibleAction => 'Abrir en la Biblia';

  @override
  String get previousChapterTooltip => 'Capítulo anterior';

  @override
  String get nextChapterTooltip => 'Capítulo siguiente';

  @override
  String get sourceDetailsTitle => 'Detalles de la fuente';

  @override
  String get quoteSpeakerLabel => 'Hablante de la cita';

  @override
  String get lemmaLabel => 'Lema';

  @override
  String get morphologyLabel => 'Morfología';

  @override
  String get translationNotAvailable => 'Traducción no disponible.';

  @override
  String get currentTranslationNotAvailable => 'La traducción actual no está disponible.';

  @override
  String get saveNoteFailed => 'No se pudo guardar la nota. Inténtalo de nuevo.';

  @override
  String get saveAction => 'Guardar';

  @override
  String get noteFieldLabel => 'Nota';

  @override
  String get noteFieldHint => 'Escribe tu nota aquí.';

  @override
  String get primaryVerseTitle => 'Versículo principal';

  @override
  String get removeVerseTitle => '¿Quitar el versículo?';

  @override
  String get addVerseAction => 'Añadir versículo';

  @override
  String get connectedHighlightTitle => 'Resaltado vinculado';

  @override
  String get noneOption => 'Ninguno';

  @override
  String get connectedHighlightDescription => 'Esta nota mantendrá un resaltado vinculado en su versículo principal.';

  @override
  String get labelsFieldLabel => 'Etiquetas';

  @override
  String get labelsFieldHint => 'Añadir una etiqueta';

  @override
  String get onlyStandaloneHighlightsRemovable => 'Aquí solo se pueden quitar resaltados independientes. Edita una nota para cambiar su resaltado.';

  @override
  String noteVerseLimit(int count) {
    return 'Las notas pueden vincularse a un máximo de $count versículos a la vez. Selecciona un rango menor.';
  }

  @override
  String get deleteAnnotationTitle => '¿Eliminar?';

  @override
  String get deleteAnnotationDescription => 'Esta nota o resaltado se eliminará de forma permanente.';

  @override
  String get noReferenceHistory => 'Aún no hay historial de referencias.';

  @override
  String get recentReferencesTitle => 'Referencias recientes';

  @override
  String get referencesTitle => 'Referencias';

  @override
  String get historyTooltip => 'Historial';

  @override
  String get searchBooksHint => 'Buscar libros';

  @override
  String get chaptersLabel => 'Capítulos';

  @override
  String goToReference(Object reference) {
    return 'Ir a $reference';
  }

  @override
  String versesInChapter(Object chapter) {
    return 'Versículos en $chapter';
  }

  @override
  String get keepOneTranslationMessage => 'Debe quedar al menos una traducción en este dispositivo. Descarga o importa otra antes de quitar esta.';

  @override
  String get hymnsTab => 'Himnos';

  @override
  String get hymnSearchHint => 'Número, título, letra o autor';

  @override
  String get hymnSortTooltip => 'Ordenar';

  @override
  String get hymnSortNumber => 'Por número';

  @override
  String get hymnSortAlphabetical => 'Alfabético';

  @override
  String get hymnFavoritesOnly => 'Mostrar favoritos';

  @override
  String get hymnShowAll => 'Mostrar todos los himnos';

  @override
  String get hymnCountLabel => 'Himnos';

  @override
  String get hymnNoResults => 'Ningún himno coincide con tu búsqueda.';

  @override
  String get hymnNoFavorites => 'Aún no hay favoritos. Toca la estrella de un himno para añadirlo.';

  @override
  String get hymnPickHint => 'Elige un himno para leerlo aquí.';

  @override
  String get hymnalLoadError => 'No se pudo abrir este himnario.';

  @override
  String get hymnChorusLabel => 'Coro';

  @override
  String get hymnOptionalChorus => 'Coro opcional';

  @override
  String get hymnOptionalVerse => 'Estrofa opcional';

  @override
  String get hymnAddFavorite => 'Añadir a favoritos';

  @override
  String get hymnRemoveFavorite => 'Quitar de favoritos';

  @override
  String get hymnCopied => 'Himno copiado';

  @override
  String get hymnPrint => 'Imprimir';

  @override
  String get hymnPrevious => 'Himno anterior';

  @override
  String get hymnNext => 'Himno siguiente';

  @override
  String get hymnDisplaySettings => 'Pantalla';

  @override
  String get hymnTextSize => 'Tamaño del texto';

  @override
  String get hymnChorusEveryVerse => 'Mostrar el coro después de cada estrofa';

  @override
  String get hymnChorusEveryVerseSubtitle => 'Si está desactivado, el coro aparece una vez después de la estrofa 1, como en el libro impreso.';

  @override
  String get hymnShowDetails => 'Mostrar autor, métrica y melodía';

  @override
  String get hymnShowOptional => 'Mostrar estrofas y coros opcionales';

  @override
  String get hymnAboutBook => 'Acerca de este libro';

  @override
  String get hymnReportConcern => 'Informar de un problema de derechos de autor';

  @override
  String get hymnReportUnavailable => 'No se pudo abrir la página de informe. Inténtalo más tarde.';

  @override
  String get hymnalPublisher => 'Editorial';

  @override
  String get hymnalEdition => 'Edición';

  @override
  String get hymnalIsbn => 'ISBN';

  @override
  String get hymnalCopyright => 'Derechos de autor';

  @override
  String get hymnalPermission => 'Permiso';

  @override
  String get hymnalSource => 'Origen';

  @override
  String get hymnalSourceBundled => 'Incluido con la aplicación';

  @override
  String get hymnalSourceImported => 'Importado desde un archivo de este dispositivo';

  @override
  String hymnalSourceRepository(String source) {
    return 'Descargado de $source';
  }

  @override
  String get hymnalSourceBundledShort => 'Incluido';

  @override
  String get hymnalSourceImportedShort => 'Importado';

  @override
  String get hymnalSourceRepositoryShort => 'Descargado';

  @override
  String get hymnalThirdPartyNotice => 'Este libro no viene con la aplicación. Sus derechos son responsabilidad de quien lo proporcionó.';

  @override
  String get hymnalLibraryTitle => 'Himnarios';

  @override
  String get hymnalManageBooks => 'Administrar himnarios';

  @override
  String get hymnalInstalledSection => 'En este dispositivo';

  @override
  String get hymnalAvailableSection => 'Disponibles en repositorios';

  @override
  String get hymnalImportFile => 'Importar un archivo de himnario';

  @override
  String get hymnalImportSubtitle => 'Archivos JSON de himnario (.json o .json.gz)';

  @override
  String hymnalImported(String title) {
    return 'Se añadió «$title»';
  }

  @override
  String hymnalImportFailed(String error) {
    return 'No se pudo importar: $error';
  }

  @override
  String get hymnalOpenBook => 'Abrir';

  @override
  String hymnalDeleteTitle(String title) {
    return '¿Quitar «$title»?';
  }

  @override
  String get hymnalDeleteMessage => 'El libro se quita de este dispositivo. Tus favoritos se conservan por si lo vuelves a añadir.';

  @override
  String get hymnalNoRepoBooks => 'Tus repositorios aún no ofrecen himnarios.';

  @override
  String get hymnalDownload => 'Descargar';

  @override
  String get hymnalDownloaded => 'Instalado';

  @override
  String get hymnalNotDownloadable => 'Solo listado: no disponible para descargar';

  @override
  String hymnalDownloadFailed(String error) {
    return 'Error al descargar: $error';
  }

  @override
  String get manageRepositories => 'Administrar repositorios';

  @override
  String get manageRepositoriesSubtitle => 'De dónde se pueden descargar himnarios';

  @override
  String get repositoriesTitle => 'Repositorios';

  @override
  String get repositoriesIntro => 'Los repositorios listan himnarios que puedes descargar. El oficial lo gestionan los desarrolladores de esta aplicación; los demás, terceros.';

  @override
  String get repositoryOfficial => 'Oficial';

  @override
  String get repositoryAdd => 'Añadir repositorio';

  @override
  String get repositoryUrlLabel => 'Dirección del repositorio (https://…)';

  @override
  String get repositoryCheck => 'Comprobar';

  @override
  String repositoryAdded(String name) {
    return 'Se añadió «$name»';
  }

  @override
  String repositoryAddFailed(String error) {
    return 'No se pudo añadir el repositorio: $error';
  }

  @override
  String get repositoryRefresh => 'Actualizar';

  @override
  String get repositoryRemove => 'Quitar';

  @override
  String repositoryRemoveTitle(String name) {
    return '¿Quitar «$name»?';
  }

  @override
  String get repositoryRemoveMessage => 'Los himnarios descargados de este repositorio también se quitarán de este dispositivo.';

  @override
  String get repositoryLoadFailed => 'No se puede cargar este repositorio ahora.';

  @override
  String repositoryMaintainer(String name) {
    return 'Mantenido por $name';
  }

  @override
  String get repositoryOwnerNote => 'Del propietario del repositorio:';

  @override
  String get repositoryDisclaimerTitle => 'Repositorio de terceros';

  @override
  String get repositoryDisclaimerBody => 'Este repositorio lo gestiona un tercero, no los desarrolladores de esta aplicación. No alojamos, revisamos ni distribuimos su contenido, y no podemos confirmar que su propietario tenga permiso para compartirlo. Eres responsable de lo que descargas. Para informar de un problema de derechos de autor, usa «Informar de un problema de derechos de autor» en la página «Acerca de» del libro, que contacta con el propietario del repositorio.';

  @override
  String get repositoryDisclaimerAccept => 'Entiendo que este contenido no lo proporciona esta aplicación';

  @override
  String get legalTitle => 'Aviso legal y solicitudes de retirada';

  @override
  String get legalSubtitle => 'Derechos del contenido, fuentes de terceros y cómo solicitar la retirada';

  @override
  String get legalBundledHeading => 'Contenido incluido con la aplicación';

  @override
  String get legalBundledBody => 'Los himnarios incluidos con la aplicación se distribuyen con permiso de sus editoriales. Los avisos de derechos y permisos de cada libro aparecen en su página «Acerca de» y se añaden a cada himno que copies, compartas o imprimas.';

  @override
  String get legalThirdPartyHeading => 'Repositorios de terceros';

  @override
  String get legalThirdPartyBody => 'Los repositorios que añades tú mismo los gestionan otras personas. Los desarrolladores de esta aplicación no alojan, revisan ni distribuyen su contenido, y no garantizamos que sus propietarios tengan derecho a compartirlo. Las solicitudes sobre ese contenido deben dirigirse al propietario del repositorio, cuyo contacto aparece en la página «Acerca de» de cada libro.';

  @override
  String get legalImportedHeading => 'Archivos que importas';

  @override
  String get legalImportedBody => 'Los archivos importados se quedan en tu dispositivo y la aplicación nunca los comparte. Importa solo archivos que tengas derecho a usar.';

  @override
  String get legalTakedownHeading => 'Solicitudes de retirada';

  @override
  String get legalTakedownBody => 'Si tienes los derechos de contenido incluido en la aplicación o en el repositorio oficial y quieres que se retire, envía una solicitud de retirada. Indica el libro y los números de himno, la obra que te pertenece y cómo contactarte. Una vez confirmada, el contenido se retira del repositorio oficial y los libros retirados se eliminan de los dispositivos la próxima vez que la aplicación actualice sus repositorios.';

  @override
  String get legalReportButton => 'Enviar solicitud de retirada';

  @override
  String hymnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count himnos',
      one: '1 himno',
    );
    return '$_temp0';
  }

  @override
  String get repositoryGuide => 'Cómo funcionan los repositorios y cómo crear el tuyo';

  @override
  String get hymnalNameTitle => 'Nombra este himnario';

  @override
  String get hymnalNameLabel => 'Nombre';

  @override
  String get hymnalNameRequired => 'Escribe un nombre';

  @override
  String get hymnalShortNameLabel => 'Nombre corto (opcional)';

  @override
  String get hymnalShortNameHelper => 'Se muestra arriba en la pestaña Himnos, p. ej. BHB';

  @override
  String get hymnalImportAction => 'Importar';

  @override
  String hymnalImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count himnos.',
      one: 'Se encontró 1 himno.',
    );
    return '$_temp0';
  }

  @override
  String get hymnalImportReplaces => 'Este libro ya está en el dispositivo. Importarlo lo reemplaza; tus favoritos se conservan.';

  @override
  String get hymnalRename => 'Cambiar nombre';

  @override
  String get hymnalRenameAction => 'Guardar';

  @override
  String get hymnalImportGuide => 'Cómo importar';

  @override
  String get hymnalMakeGuide => 'Crea tu propio archivo de himnario';

  @override
  String get linkOpenFailed => 'No se pudo abrir el enlace.';

  @override
  String get reportChooseRoute => '¿Cómo quieres enviarlo?';

  @override
  String reportByEmail(String email) {
    return 'Correo a $email';
  }

  @override
  String get reportByEmailSubtitle => 'Privado. Abre tu aplicación de correo.';

  @override
  String get reportByGitHub => 'Abrir un issue en GitHub';

  @override
  String get reportByGitHubSubtitle => 'Público: cualquiera puede leerlo. Requiere una cuenta de GitHub.';

  @override
  String reportNoEmailApp(String email) {
    return 'No se abrió ninguna aplicación de correo. Escribe a $email.';
  }

  @override
  String get hymnTextSmaller => 'Texto más pequeño';

  @override
  String get hymnTextLarger => 'Texto más grande';

  @override
  String get hymnOpenOnNumber => 'Abrir un himno al escribir su número';

  @override
  String get hymnOpenOnNumberSubtitle => 'Al escribir 122 en la búsqueda se abre el himno 122. Si hay números más largos que empiezan igual (12 → 120–129), se abre tras una breve pausa.';

  @override
  String get settingsAppStartup => 'Inicio de la aplicación';

  @override
  String get settingsOpenBibleTabTitle => 'Abrir la pestaña Biblia por defecto';

  @override
  String get settingsOpenBibleTabSubtitle => 'Al abrir la aplicación, empezar en la página de la Biblia en lugar de la pestaña Inicio.';

  @override
  String get settingsBibleViewerSection => 'Visor de la Biblia';

  @override
  String get settingsShowIntroductionsTitle => 'Mostrar introducciones';

  @override
  String get settingsShowIntroductionsSubtitle => 'Mostrar las introducciones de los libros y los textos preliminares cuando existan.';

  @override
  String get settingsBoldDivineNameTitle => 'Nombre divino en negrita (SEÑOR)';

  @override
  String get settingsBoldDivineNameSubtitle => 'Mostrar el nombre divino (SEÑOR / Yahveh) en negrita. Desactivado por defecto: actívalo si tu traducción lo marca.';

  @override
  String get settingsUnderlineProperNamesTitle => 'Subrayar nombres propios';

  @override
  String get settingsUnderlineProperNamesSubtitle => 'Subrayar los nombres propios cuando la fuente los marca.';

  @override
  String get settingsHighlightStrongsTitle => 'Resaltar palabras de Strong';

  @override
  String get settingsHighlightStrongsSubtitle => 'Subrayar y colorear las palabras que la fuente vincula a números de Strong u otras etiquetas de palabras. Desactivado por defecto.';

  @override
  String get settingsBracketAdditionsTitle => 'Poner entre corchetes las adiciones del traductor';

  @override
  String get settingsBracketAdditionsSubtitle => 'Mostrar entre [corchetes] las palabras añadidas por los traductores. Desactívalo si prefieres solo la cursiva.';

  @override
  String get settingsSourceBoldTitle => 'Usar la negrita de la fuente';

  @override
  String get settingsSourceBoldSubtitle => 'Respetar el énfasis en negrita del formato de origen en etiquetas como palabras clave y tramos explícitamente en negrita.';

  @override
  String get settingsSourceDetailsTitle => 'Mostrar detalles de la fuente';

  @override
  String get settingsSourceDetailsSubtitle => 'Mostrar en la hoja de detalles del versículo datos de estudio como números de Strong, lemas, morfología y hablantes de las citas. Desactivado por defecto.';

  @override
  String get settingsVerseSelectorTitle => 'Activar el selector de versículos';

  @override
  String get settingsVerseSelectorSubtitle => 'Permitir que el selector de referencias llegue hasta la selección de versículos en lugar de solo elegir capítulos. Desactivado por defecto.';

  @override
  String get settingsNotesSection => 'Notas';

  @override
  String get settingsConfirmUnlinkTitle => 'Confirmar antes de quitar versículos vinculados';

  @override
  String get settingsConfirmUnlinkSubtitle => 'Mostrar un cuadro de confirmación antes de desvincular un versículo de una nota.';

  @override
  String get showNotesAcrossTranslationsSubtitle => 'Mostrar las notas y los resaltados de un versículo aunque se hayan guardado al leer otra traducción. Desactivado por defecto.';

  @override
  String get settingsAdvancedTitle => 'Avanzado';

  @override
  String get settingsAdvancedSubtitle => 'Herramientas de desarrollo: exportar bases de datos de traducciones';

  @override
  String get advancedWarning => 'Estas herramientas están pensadas para desarrollo y depuración. Los archivos de base de datos exportados contienen el contenido bíblico procesado: comprueba que tienes derecho a redistribuir una traducción antes de compartirla.';

  @override
  String get advancedCatalogUrlSaved => 'URL del catálogo de traducciones guardada.';

  @override
  String get advancedCatalogUrlReset => 'URL del catálogo de traducciones restablecida a la predeterminada.';

  @override
  String advancedCouldNotSaveCatalog(Object error) {
    return 'No se pudo guardar la URL del catálogo: $error';
  }

  @override
  String advancedCouldNotResetCatalog(Object error) {
    return 'No se pudo restablecer la URL del catálogo: $error';
  }

  @override
  String get advancedExportHeading => 'Exportar bases de datos de traducciones';

  @override
  String get advancedWebExportNotice => 'Las versiones para navegador pueden leer y almacenar traducciones en caché, pero exportar los archivos de base de datos en caché aún no está disponible en la web.';

  @override
  String advancedFailedToLoadTranslations(Object error) {
    return 'No se pudieron cargar las traducciones: $error';
  }

  @override
  String get advancedCatalogTitle => 'URL del catálogo de traducciones';

  @override
  String get advancedCatalogDescription => 'Sustituye el catálogo JSON remoto que se usa para cargar las traducciones disponibles. Déjalo en blanco o toca Restablecer para volver a la fuente predeterminada integrada.';

  @override
  String get advancedCatalogUrlLabel => 'URL del catálogo';

  @override
  String get advancedCatalogUsingDefault => 'Usando el punto de acceso al catálogo predeterminado integrado.';

  @override
  String get advancedCatalogUsingCustom => 'Usando un punto de acceso al catálogo personalizado.';

  @override
  String advancedCatalogDefaultLabel(Object url) {
    return 'Predeterminada: $url';
  }

  @override
  String get advancedResetToDefault => 'Restablecer valores predeterminados';

  @override
  String get advancedCatalogUrlInvalid => 'Introduce una URL completa como https://example.com/catalog.json';

  @override
  String get advancedCatalogUrlNeedsHttps => 'Las URL del catálogo deben usar https:// (http:// solo se permite para localhost).';

  @override
  String advancedExportCompleted(Object name) {
    return 'Exportación completada para $name.';
  }

  @override
  String advancedExportFailed(Object error) {
    return 'Error al exportar: $error';
  }

  @override
  String get exportAction => 'Exportar';

  @override
  String get syncTitle => 'Sincronización';

  @override
  String get syncUnavailableOnWeb => 'La sincronización con Google no está disponible en el navegador';

  @override
  String get syncUnavailableOnWebHint => 'Usa la aplicación móvil o de escritorio para sincronizar las notas.';

  @override
  String get syncNotConfigured => 'La sincronización con Google no está configurada en esta versión';

  @override
  String get syncNotConfiguredHint => 'Faltan los ID de cliente de OAuth: consulta docs/google_sync_setup.md.';

  @override
  String get syncSignInTitle => 'Iniciar sesión con Google';

  @override
  String get syncSignInSubtitle => 'Haz una copia de seguridad de tus notas, resaltados, lista de oración y ajustes en tu propio Google Drive y sincronízalos, junto con tu posición de lectura, entre tus dispositivos.';

  @override
  String get syncModeTitle => 'Modo de sincronización';

  @override
  String get syncModeDescription => 'El modo automático sincroniza tras cambiar tus notas, tu lista de oración o tus ajustes, al abrir la aplicación y al salir de ella. El modo manual solo sincroniza al tocar Sincronizar ahora.';

  @override
  String syncContinueReading(Object place) {
    return '¿Seguir leyendo $place desde tu otro dispositivo?';
  }

  @override
  String get syncContinueReadingAction => 'Abrir';

  @override
  String get syncModeAutomatic => 'Automático';

  @override
  String get syncModeManual => 'Manual';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncNotSyncedYet => 'Aún no sincronizado';

  @override
  String syncLastSynced(Object when) {
    return 'Última sincronización: $when';
  }

  @override
  String get syncJustNow => 'ahora mismo';

  @override
  String syncMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String syncHoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get syncChooseTitle => 'Elegir qué sincronizar';

  @override
  String get syncChooseEverything => 'Todo';

  @override
  String syncChooseSome(int count, int total) {
    return '$count de $total elementos';
  }

  @override
  String get syncChooseNothing => 'Nada';

  @override
  String get syncEverythingTitle => 'Sincronizar todo';

  @override
  String get syncEverythingSubtitle => 'Incluye también lo que se sincronice en versiones futuras.';

  @override
  String get syncTypeNotes => 'Notas y resaltados';

  @override
  String get syncTypeNotesSubtitle => 'Tus notas, resaltados y los versículos vinculados';

  @override
  String get syncTypePrayerList => 'Lista de oración';

  @override
  String get syncTypePrayerListSubtitle => 'Nombres y peticiones de tu lista de oración';

  @override
  String get syncTypeSettings => 'Ajustes';

  @override
  String get syncTypeSettingsSubtitle => 'Tema, idioma y cómo se muestra el texto bíblico';

  @override
  String get syncTypeReadingPosition => 'Posición de lectura';

  @override
  String get syncTypeReadingPositionSubtitle => 'Ofrece continuar donde dejaste de leer en otro dispositivo';

  @override
  String get syncChooseFooter => 'Estas opciones solo se aplican a este dispositivo. Al desactivar un elemento deja de sincronizarse aquí; la copia de tu Google Drive se conserva y lo que cambies mientras tanto se sincroniza al volver a activarlo.';

  @override
  String get syncTypeHymnFavorites => 'Himnos favoritos';

  @override
  String get syncTypeHymnFavoritesSubtitle => 'Los himnos que marcaste con estrella, en todos los himnarios';

  @override
  String get syncTypeHymnBooks => 'Himnarios';

  @override
  String get syncTypeHymnBooksSubtitle => 'Qué libros tienes. Los libros de un repositorio se ofrecen para descargar en tus otros dispositivos';

  @override
  String get syncTypeImportedHymnBooks => 'Archivos de himnarios importados';

  @override
  String get syncTypeImportedHymnBooksSubtitle => 'También copia a tu Google Drive los libros que importaste de un archivo, para que tus otros dispositivos puedan descargarlos. Sincroniza solo libros que tengas derecho a copiar.';

  @override
  String get deleteDataTitle => 'Eliminar tus datos';

  @override
  String get deleteDataEntrySubtitle => 'Quita notas, listas y otros datos de este dispositivo o de tu Google Drive';

  @override
  String get deleteDataWhat => 'Qué eliminar';

  @override
  String get deleteDataWhere => 'Dónde';

  @override
  String get deleteDataHymnBooksHint => 'Libros descargados e importados, y sus archivos sincronizados. Los libros incluidos se conservan.';

  @override
  String get deleteDataSettingsHint => 'En este dispositivo, los ajustes vuelven a sus valores predeterminados.';

  @override
  String get deleteDataOnDevice => 'Este dispositivo';

  @override
  String get deleteDataOnDrive => 'Google Drive';

  @override
  String get deleteDataBoth => 'Ambos';

  @override
  String get deleteDataOnDeviceHint => 'Se conserva la copia de tu Google Drive. La sincronización de estos elementos se detiene en este dispositivo; si no, la próxima sincronización los traería de vuelta.';

  @override
  String get deleteDataOnDriveHint => 'Este dispositivo conserva sus datos. La sincronización de estos elementos se detiene en este dispositivo; si no, la próxima sincronización los volvería a subir.';

  @override
  String get deleteDataBothHint => 'Se elimina aquí y en tu Google Drive. Otros dispositivos que aún sincronicen estos elementos volverán a subir su propia copia; elimínalos también allí o desactiva su sincronización.';

  @override
  String get deleteDataSignedOutHint => 'No has iniciado sesión, así que solo se pueden eliminar los datos de este dispositivo.';

  @override
  String get deleteDataAction => 'Eliminar';

  @override
  String get deleteDataConfirmTitle => '¿Eliminar estos datos?';

  @override
  String deleteDataConfirmBody(String items, String place) {
    return 'Se eliminará $items de: $place. No se puede deshacer.';
  }

  @override
  String get deleteDataDone => 'Eliminado.';

  @override
  String deleteDataFailed(String error) {
    return 'No se pudo eliminar todo: $error';
  }

  @override
  String get hymnalFromOtherDevicesSection => 'De tus otros dispositivos';

  @override
  String get hymnalImportedOnOtherDevice => 'Importado en otro dispositivo';

  @override
  String get hymnalRemoveFromList => 'Quitar de la lista';

  @override
  String get syncNowAction => 'Sincronizar ahora';

  @override
  String get signOutAction => 'Cerrar sesión';

  @override
  String get noteStorageTitle => 'Almacenamiento de notas';

  @override
  String get noteStorageCalculating => 'Calculando el tamaño de la base de datos local de notas…';

  @override
  String noteStorageCounts(int active, int deleted) {
    return '$active activas • $deleted marcas de eliminación';
  }

  @override
  String get purgeDeletedNotesTitle => 'Eliminar notas borradas antiguas';

  @override
  String get purgeDeletedNotesSubtitle => 'Elimina las marcas de eliminación de más de 30 días para mantener el almacenamiento ordenado sin borrar las notas activas.';

  @override
  String get resetNotesTitle => 'Restablecer todas las notas guardadas';

  @override
  String get resetNotesSubtitle => 'Borra todas las notas y los resaltados de este dispositivo.';

  @override
  String get exportNotesTitle => 'Exportar notas';

  @override
  String get exportNotesSubtitle => 'Guarda todas las notas y los resaltados en un archivo de copia de seguridad SQLite.';

  @override
  String get importNotesTitle => 'Importar notas';

  @override
  String get importNotesSubtitle => 'Combina las notas de un archivo de copia de seguridad. Nunca sobrescribe ediciones locales más recientes.';

  @override
  String get notAvailableInBrowser => 'No disponible en el navegador.';

  @override
  String get notesExportedMessage => 'Notas exportadas.';

  @override
  String notesExportFailedMessage(Object error) {
    return 'Error al exportar: $error';
  }

  @override
  String notesImportAllUpToDate(int total) {
    return 'Importación terminada: las $total notas ya estaban actualizadas.';
  }

  @override
  String notesImportApplied(int applied, int total) {
    return 'Se importaron $applied de $total notas.';
  }

  @override
  String notesImportAppliedWithUpToDate(int applied, int total, int upToDate) {
    return 'Se importaron $applied de $total notas ($upToDate ya estaban actualizadas).';
  }

  @override
  String notesCleanupRemoved(int count) {
    return 'Se eliminaron $count notas borradas antiguas.';
  }

  @override
  String get notesCleanupNothing => 'Todavía no hay notas borradas antiguas que limpiar.';

  @override
  String notesCleanupFailed(Object error) {
    return 'Error al limpiar: $error';
  }

  @override
  String get notesResetDialogTitle => '¿Restablecer todas las notas?';

  @override
  String get notesResetDialogSignedIn => 'Esto elimina todas las notas y los resaltados guardados solo de este dispositivo. Las notas sincronizadas con Google Drive se volverán a descargar en la próxima sincronización: cierra sesión primero para mantener este dispositivo vacío.';

  @override
  String get notesResetDialogLocal => 'Esto elimina de forma permanente todas las notas y los resaltados guardados en este dispositivo.';

  @override
  String get deleteAllAction => 'Eliminar todo';

  @override
  String get notesAllDeletedMessage => 'Se eliminaron todas las notas de este dispositivo.';

  @override
  String notesResetFailed(Object error) {
    return 'Error al restablecer: $error';
  }

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSoft => 'Suave';

  @override
  String get themeBlack => 'Negro';

  @override
  String get themeWhite => 'Blanco';

  @override
  String get themeBlue => 'Azul';

  @override
  String get themeRed => 'Rojo';

  @override
  String get bibleLoadErrorParse => 'Se produjo un error al procesar el archivo de la Biblia. Prueba con otra traducción o ponte en contacto con el soporte.';

  @override
  String get bibleLoadErrorOpenForSession => 'Se produjo un error al abrir el archivo de la Biblia para esta sesión.';

  @override
  String get bibleLoadErrorImport => 'Se produjo un error al importar el archivo de la Biblia. Comprueba que el archivo seleccionado sea una Biblia XML válida o una base de datos de traducción SQLite exportada.';

  @override
  String get bibleLoadErrorLoad => 'Se produjo un error al cargar la Biblia. Prueba con otra traducción o ponte en contacto con el soporte.';

  @override
  String get readerSortAlphabeticallyTooltip => 'Ordenar alfabéticamente';

  @override
  String get readerSortCanonicalTooltip => 'Mostrar orden canónico';

  @override
  String get pickChapterPrompt => 'Elige un capítulo.';

  @override
  String get pickChapterOrVersePrompt => 'Elige un capítulo y, si quieres, un versículo.';

  @override
  String savedAnnotationsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anotaciones guardadas',
      one: 'Anotación guardada',
    );
    return '$_temp0';
  }

  @override
  String get savedHighlightLabel => 'Resaltado guardado';

  @override
  String versesSelectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos seleccionados',
      one: '1 versículo seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get savedNoteBadge => 'nota guardada';

  @override
  String get savedHighlightBadge => 'resaltado guardado';

  @override
  String get verseCopiedMessage => 'Versículo copiado.';

  @override
  String highlightSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resaltados guardados para $count versículos.',
      one: 'Resaltado guardado.',
    );
    return '$_temp0';
  }

  @override
  String highlightRemovedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resaltados eliminados.',
      one: 'Resaltado eliminado.',
    );
    return '$_temp0';
  }

  @override
  String get introductionLabel => 'Introducción';

  @override
  String get strongsLabel => 'Strong';

  @override
  String get strongsHebrew => 'Hebreo';

  @override
  String get strongsGreek => 'Griego';

  @override
  String get strongsPronunciation => 'Pronunciación';

  @override
  String get strongsOrigin => 'Origen';

  @override
  String get strongsDefinition => 'Definición';

  @override
  String get strongsKjvUsage => 'Traducciones en la KJV';

  @override
  String get strongsFindVerses => 'Buscar todos los versículos';

  @override
  String get strongsWordsTitle => 'Palabras Strong';

  @override
  String get strongsWordsHint => 'Toca una palabra para consultarla.';

  @override
  String get strongsLexiconCredit => 'El texto del diccionario de Strong (James Strong, 1890/1894) es de dominio público, preparado para uso digital por OpenScriptures, David Troidl, David Instone-Brewer y Ulrik Petersen.';

  @override
  String strongsNoEntry(String id) {
    return 'No hay entrada de diccionario para $id.';
  }

  @override
  String strongsConcordanceTitle(String id) {
    return 'Versículos con Strong $id';
  }

  @override
  String get settingsBookNamesTitle => 'Nombres de los libros';

  @override
  String get settingsBookNamesSubtitle => 'Elige de dónde provienen los nombres de los libros de la Biblia.';

  @override
  String get bookNamesFromTranslation => 'De la traducción';

  @override
  String get bookNamesAppLanguage => 'Idioma de la aplicación';

  @override
  String get bookNamesBoth => 'Ambos';

  @override
  String get noteDetailsTitle => 'Detalles de la nota';

  @override
  String get highlightDetailsTitle => 'Detalles del resaltado';

  @override
  String get openInReaderAction => 'Abrir en el lector';

  @override
  String get newNoteTitle => 'Nueva nota';

  @override
  String get editNoteTitle => 'Editar nota';

  @override
  String removeVerseDescription(Object reference) {
    return '$reference se desvinculará de esta nota.';
  }

  @override
  String translationNotInstalledOpeningIn(Object translation, Object fallback) {
    return '«$translation» no está instalada. Se abrirá en $fallback.';
  }

  @override
  String translationNotInstalledOpeningCurrent(Object translation) {
    return '«$translation» no está instalada. Se abrirá en la traducción actual.';
  }

  @override
  String get couldNotOpenReferenceMessage => 'No se pudo abrir la referencia.';

  @override
  String get notesEmptyMessage => 'Aún no hay notas ni resaltados guardados. Selecciona un versículo en el lector para crear uno.';

  @override
  String get notesNoMatchMessage => 'Ninguna nota coincide con tu búsqueda o tus filtros.';

  @override
  String get clearFiltersAction => 'Borrar filtros';

  @override
  String get deleteNoteDescription => 'Esta nota y todos sus versículos vinculados se eliminarán de forma permanente.';

  @override
  String get failedToDeleteNote => 'No se pudo eliminar la nota.';

  @override
  String failedToLoadNotes(Object error) {
    return 'No se pudieron cargar las notas: $error';
  }

  @override
  String get notesTitle => 'Notas';

  @override
  String get searchNotesTooltip => 'Buscar notas';

  @override
  String get searchNotesHint => 'Busca notas, etiquetas o un versículo como Juan 3:16';

  @override
  String get filterTypeLabel => 'Tipo';

  @override
  String get filterTranslationLabel => 'Traducción';

  @override
  String get filterTagsLabel => 'Etiquetas';

  @override
  String downloadOnlyHttps(Object scheme) {
    return 'Las descargas deben usar https:// (se recibió «$scheme://»).';
  }

  @override
  String downloadTooLarge(int limit) {
    return 'El archivo supera el límite de descarga de $limit MB.';
  }

  @override
  String downloadExceededLimit(int limit) {
    return 'La descarga superó el límite de $limit MB y se canceló.';
  }

  @override
  String get downloadTimedOut => 'Se agotó el tiempo de espera. Comprueba tu conexión a Internet e inténtalo de nuevo.';

  @override
  String downloadRequestFailed(Object error) {
    return 'La solicitud falló: $error';
  }

  @override
  String get downloadIntegrityFailed => 'El archivo descargado no superó la comprobación de integridad (SHA-256 distinto). Puede estar dañado o alterado; inténtalo de nuevo.';

  @override
  String translationNotFoundMessage(Object id) {
    return 'No se encontró la traducción $id.';
  }

  @override
  String get onlyImportedCanBeDeleted => 'Solo se pueden eliminar las traducciones importadas.';

  @override
  String get importedMustBeDeleted => 'Las traducciones importadas deben eliminarse, no quitarse como descargas.';

  @override
  String get bundledCannotBeRemoved => 'Las traducciones incluidas no se pueden quitar.';

  @override
  String get importFileMissing => 'El archivo de la Biblia seleccionado no existe.';

  @override
  String get importNoBooks => 'El archivo seleccionado no contenía ningún libro de la Biblia.';

  @override
  String get importInvalidAbbreviation => 'Introduce una abreviatura válida.';

  @override
  String get importSqliteNoBooks => 'La base de datos SQLite seleccionada no contenía ningún libro de la Biblia.';

  @override
  String importAbbreviationExists(Object abbreviation) {
    return 'Ya existe una traducción con la abreviatura $abbreviation.';
  }

  @override
  String get archiveTooLarge => 'Este archivo ZIP declara más datos sin comprimir de los que la aplicación permite y fue rechazado.';

  @override
  String get archiveInvalid => 'No se pudo abrir este archivo ZIP. El archivo parece no ser válido o estar dañado.';

  @override
  String get archiveNotText => 'No se pudo decodificar este archivo como texto bíblico.';

  @override
  String get archiveUsfmUnsupported => 'Este ZIP contiene archivos USFM, pero la importación de USFM aún no está disponible. Usa en su lugar un ZIP USFX o una traducción XML.';

  @override
  String get archiveNoXml => 'Este archivo ZIP no contenía ningún archivo XML de la Biblia compatible.';

  @override
  String noDownloadArtifactMessage(Object name) {
    return 'No hay ninguna descarga compatible disponible para $name.';
  }

  @override
  String sessionReadUnavailableMessage(Object name) {
    return 'Abrir $name solo para esta sesión aún no está disponible. Descárgala primero.';
  }

  @override
  String remoteNoBooksMessage(Object name) {
    return 'La traducción $name no contenía ningún libro de la Biblia.';
  }

  @override
  String downloadedSqliteNoBooksMessage(Object id) {
    return 'La traducción descargada $id no contenía ningún libro de la Biblia.';
  }

  @override
  String get menuPrayerList => 'Lista de oración';

  @override
  String get prayerRemoved => 'Quitado de tu lista de oración';

  @override
  String get prayerUndo => 'Deshacer';

  @override
  String get prayerEmptyTitle => 'Tu lista de oración está vacía';

  @override
  String get verseOfDayTitle => 'Versículo del día';

  @override
  String get verseOfDayReadInContext => 'Leer en contexto';

  @override
  String get verseOfDayCopy => 'Copiar versículo';

  @override
  String get verseOfDayCopied => 'Versículo copiado';

  @override
  String get verseOfDayLoadError => 'No se pudo cargar el versículo de hoy. Inténtalo de nuevo.';

  @override
  String get verseOfDayUnavailable => 'El versículo de hoy no está disponible en este momento.';

  @override
  String get homeGreetingMorning => 'Buenos días';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String get homeContinueReading => 'Seguir leyendo';

  @override
  String get verseOfDayShare => 'Compartir versículo';

  @override
  String get verseOfDayPreviousDays => 'Días anteriores';

  @override
  String get verseOfDayPreviousDay => 'Día anterior';

  @override
  String get verseOfDayNextDay => 'Día siguiente';

  @override
  String get verseOfDayPickDate => 'Elegir una fecha';

  @override
  String get verseOfDayToday => 'Hoy';

  @override
  String get verseOfDayYesterday => 'Ayer';

  @override
  String get verseOfDayDayUnavailable => 'El versículo de este día no está disponible.';

  @override
  String get prayerEmptyMessage => 'Añade las personas, eventos y peticiones que quieras recordar en oración. Desliza una oración hacia la izquierda para quitarla.';

  @override
  String prayerTabPraying(int count) {
    return 'Orando ($count)';
  }

  @override
  String prayerTabAnswered(int count) {
    return 'Respondidas ($count)';
  }

  @override
  String get prayerAddAction => 'Añadir oración';

  @override
  String get prayerStartPrayingTitle => 'Tiempo de orar';

  @override
  String get prayerStartPraying => 'Empezar';

  @override
  String prayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oraciones',
      one: '1 oración',
    );
    return '$_temp0';
  }

  @override
  String prayerAnsweredOn(String date) {
    return 'Respondida el $date';
  }

  @override
  String get prayerAnsweredEmptyTitle => 'Aún no hay oraciones respondidas';

  @override
  String get prayerAnsweredEmptyMessage => 'Cuando una oración sea respondida, márcala como respondida y pasará aquí: un recuerdo de la fidelidad de Dios.';

  @override
  String get prayerNewTitle => 'Nueva oración';

  @override
  String get prayerEditTitle => 'Oración';

  @override
  String get prayerNotFound => 'Esta oración fue quitada.';

  @override
  String get prayerTitleLabel => 'Oración';

  @override
  String get prayerTitleHint => '¿Por quién o por qué oras?';

  @override
  String get prayerDetailsLabel => 'Detalles';

  @override
  String get prayerDetailsHint => 'Lo que quieras recordar (opcional)';

  @override
  String get prayerVerseAdd => 'Añadir un versículo';

  @override
  String get prayerVerseRemove => 'Quitar versículo';

  @override
  String get prayerVerseShow => 'Leer este pasaje';

  @override
  String get prayerVerseChange => 'Cambiar';

  @override
  String get prayerBackToPrayer => 'Volver a la oración';

  @override
  String get prayerMarkAnswered => 'Marcar como respondida';

  @override
  String get prayerMoveBack => 'Volver a orar por ella';

  @override
  String get prayerDelete => 'Eliminar oración';

  @override
  String get prayerAnswerEdit => 'Editar respuesta';

  @override
  String get prayerAnswerDialogTitle => '¿Cómo fue respondida?';

  @override
  String get prayerAnswerDialogHint => 'Opcional';

  @override
  String get prayerDiscardTitle => '¿Descartar los cambios?';

  @override
  String get prayerDiscardAction => 'Descartar';

  @override
  String get prayerKeepEditing => 'Seguir editando';

  @override
  String prayerProgress(int current, int total) {
    return '$current de $total';
  }

  @override
  String get prayerAmen => 'Amén';

  @override
  String get prayerNext => 'Siguiente';

  @override
  String get prayerAnsweredAction => 'Respondida';

  @override
  String get prayerSessionNone => 'Vuelve cuando estés listo para orar.';

  @override
  String prayerSessionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oraste por $count peticiones.',
      one: 'Oraste por 1 petición.',
    );
    return '$_temp0';
  }

  @override
  String get prayerSessionClose => 'Listo';

  @override
  String get prayerReminderTitle => 'Recordatorio diario';

  @override
  String get prayerReminderSubtitle => 'Una notificación cada día para orar';

  @override
  String get prayerReminderTime => 'Hora';

  @override
  String get prayerReminderDenied => 'Las notificaciones están desactivadas para From Gravel Hill Bible. Permítelas en los ajustes del dispositivo para recibir el recordatorio.';

  @override
  String get prayerReminderNotificationTitle => 'Tiempo de orar';

  @override
  String get prayerReminderNotificationBody => 'Dedica un momento a tu lista de oración.';

  @override
  String get prayerSelectionAction => 'Orar';

  @override
  String get menuVersesOfTheDay => 'Versículo del día';

  @override
  String get menuHelp => 'Ayuda';

  @override
  String get menuDonate => 'Donar';

  @override
  String get menuGitHubRepository => 'Repositorio de GitHub';

  @override
  String get comingSoonFeatureFallback => 'Función';

  @override
  String comingSoonTitle(Object title) {
    return '$title aún no está disponible.';
  }

  @override
  String get comingSoonBody => 'Esta entrada del menú ahora se redirige a propósito en lugar de apuntar a una pantalla que no existe.';

  @override
  String get otherPageTitle => 'Otra página';

  @override
  String get otherPageBody => 'Esta página no forma parte de las pestañas inferiores';

  @override
  String downloadHttpError(int code) {
    return 'El servidor respondió con un error (HTTP $code).';
  }

  @override
  String get downloadConnectionFailed => 'No se pudo conectar. Comprueba tu conexión a Internet e inténtalo de nuevo.';

  @override
  String get syncReconnectHint => 'Toca Sincronizar ahora para volver a conectar Google Drive.';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String get termsOfServiceTitle => 'Términos del servicio';

  @override
  String get webSyncIntroTitle => '¿Proteger tus notas?';

  @override
  String get webSyncIntroWhy => 'Inicia sesión con Google para hacer una copia de seguridad de tus notas y resaltados y mantenerlos iguales en todos tus dispositivos. En la aplicación web es aún más importante: las notas se guardan en este navegador y borrar sus datos de navegación las eliminaría.';

  @override
  String get webSyncIntroPrivacy => 'Se guardan solo en una carpeta privada de la aplicación en tu propio Google Drive. La aplicación no puede ver tus otros archivos y no existe ningún servidor de From Gravel Hill Bible.';

  @override
  String get webSyncIntroLater => 'Puedes activarlo en cualquier momento en Ajustes → Sincronización.';

  @override
  String get notNowAction => 'Ahora no';

  @override
  String syncSignedInAs(Object email) {
    return 'Sesión iniciada como $email. Tus notas se sincronizarán.';
  }

  @override
  String get prayerBackupExport => 'Exportar lista de oración';

  @override
  String get prayerBackupImport => 'Importar lista de oración';

  @override
  String get prayerBackupHint => 'Guarda tu lista de oración en un archivo o añade nombres desde un archivo. También sirve un archivo de texto con un nombre por línea.';

  @override
  String get prayerBackupSubject => 'Lista de oración';

  @override
  String get prayerBackupExported => 'Lista de oración exportada.';

  @override
  String get prayerBackupEmpty => 'Tu lista de oración está vacía, así que no hay nada que exportar.';

  @override
  String prayerBackupExportFailed(Object error) {
    return 'Error al exportar: $error';
  }

  @override
  String get prayerBackupInvalid => 'Este archivo no es una lista de oración. Usa un archivo exportado desde esta aplicación o un archivo de texto con un nombre por línea.';

  @override
  String prayerBackupImportFailed(Object error) {
    return 'Error al importar: $error';
  }

  @override
  String prayerBackupImportApplied(int applied, int total) {
    return 'Se importaron $applied de $total entradas.';
  }

  @override
  String prayerBackupImportNothing(int total) {
    return 'Nada nuevo: las $total entradas ya están en tu lista.';
  }

  @override
  String get addToNoteAction => 'Añadir a nota';

  @override
  String get addToNoteTooltip => 'Añadir a una nota existente';

  @override
  String get addToNoteCardAction => 'Añadir';

  @override
  String get alreadyInNoteLabel => 'Ya añadido';

  @override
  String addedToNoteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos añadidos a la nota.',
      one: 'Versículo añadido a la nota.',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInNoteMessage => 'Ya está en esta nota.';

  @override
  String get addToNoteEmptyMessage => 'Aún no hay notas. Usa Nota para empezar una.';

  @override
  String get addToNoteFailed => 'No se pudo añadir a la nota. Inténtalo de nuevo.';

  @override
  String get menuMemoryGame => 'Juego de memoria';

  @override
  String get syncTypeMemoryVerses => 'Versículos para memorizar';

  @override
  String get syncTypeMemoryVersesSubtitle => 'Versículos que memorizas, con etiquetas, progreso y racha';

  @override
  String get deleteDataMemoryVersesHint => 'Incluye el progreso del juego y tu racha';

  @override
  String get memorizeAction => 'Memorizar';

  @override
  String memoryVerseLimit(int count) {
    return 'Un versículo para memorizar puede tener hasta $count versículos';
  }

  @override
  String get memoryOneBookOnly => 'Elige versículos de un solo libro para memorizar';

  @override
  String get memoryAddTitle => 'Añadir versículo';

  @override
  String get memoryChoosePassage => 'Elegir un versículo';

  @override
  String get memoryThroughVerse => 'Hasta el versículo';

  @override
  String get memoryWhichVerses => '¿Qué versículos?';

  @override
  String get memoryTagsLabel => 'Etiquetas';

  @override
  String get memoryTagsHint => 'Añade una etiqueta, como Consuelo o Salmos';

  @override
  String get memoryTextUnavailable => 'Este pasaje no está en ninguna Biblia de este dispositivo.';

  @override
  String get memoryAddedMessage => 'Añadido al juego de memoria';

  @override
  String get memoryAlreadySavedMessage => 'Ya está en el juego de memoria';

  @override
  String get memoryOpenAction => 'Abrir';

  @override
  String get memoryEmptyTitle => 'Aún no hay versículos';

  @override
  String get memoryEmptyMessage => 'Selecciona versículos en la Biblia y toca Memorizar, o añade uno aquí.';

  @override
  String get memoryAddVerseAction => 'Añadir versículo';

  @override
  String get memoryPlayAction => 'Jugar';

  @override
  String get memoryAllTags => 'Todos';

  @override
  String memoryDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos para repasar',
      one: '1 versículo para repasar',
      zero: 'Nada que repasar',
    );
    return '$_temp0';
  }

  @override
  String memoryNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos nuevos',
      one: '1 versículo nuevo',
    );
    return '$_temp0';
  }

  @override
  String memoryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count días',
      one: 'Racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String memoryXpToday(int xp, int goal) {
    return '$xp / $goal XP hoy';
  }

  @override
  String memoryMasteredCount(int count) {
    return '$count memorizados';
  }

  @override
  String get memoryModeMixed => 'Mixto';

  @override
  String get memoryModeFillBlanks => 'Completar huecos';

  @override
  String get memoryModeWordOrder => 'Ordenar palabras';

  @override
  String get memoryModeTypeIt => 'Escribir';

  @override
  String get memoryStatusNew => 'Nuevo';

  @override
  String get memoryStatusDue => 'Repasar hoy';

  @override
  String memoryStatusDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Repasar en $count días',
      one: 'Repasar mañana',
    );
    return '$_temp0';
  }

  @override
  String memoryLevelSemantics(int level, int max) {
    return 'Nivel $level de $max';
  }

  @override
  String get memoryRemovedMessage => 'Versículo eliminado';

  @override
  String get memorySettingsTitle => 'Ajustes del juego';

  @override
  String get memoryDailyGoalLabel => 'Meta diaria';

  @override
  String memoryXpAmount(int xp) {
    return '$xp XP';
  }

  @override
  String get memoryHeartsLabel => 'Corazones';

  @override
  String get memoryHeartsSubtitle => 'Cada error cuesta un corazón; el juego termina cuando se acaban';

  @override
  String get memoryNoVersesForTags => 'No hay versículos con estas etiquetas';

  @override
  String get memoryPractiseVerseAction => 'Practicar este versículo';

  @override
  String memoryPlayedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jugado $count veces',
      one: 'Jugado una vez',
      zero: 'Aún sin jugar',
    );
    return '$_temp0';
  }

  @override
  String get memoryLearnTitle => 'Léelo';

  @override
  String get memoryLearnHint => 'Lee el versículo en voz alta y luego continúa.';

  @override
  String get memoryFillTitle => 'Completa los huecos';

  @override
  String get memoryOrderTitle => 'Pon las palabras en orden';

  @override
  String get memoryTypeTitle => 'Escribe la primera letra de cada palabra';

  @override
  String memoryPartOf(int index, int count) {
    return 'Parte $index de $count';
  }

  @override
  String get memoryContinue => 'Continuar';

  @override
  String get memoryPerfect => '¡Perfecto!';

  @override
  String get memoryWellDone => 'Bien hecho';

  @override
  String memoryMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get memoryOutOfHeartsTitle => 'Sin corazones';

  @override
  String get memoryOutOfHeartsMessage => 'Lee el versículo una vez más e inténtalo de nuevo.';

  @override
  String get memoryTryAgain => 'Intentar de nuevo';

  @override
  String get memoryDone => 'Listo';

  @override
  String get memorySessionCompleteTitle => '¡Juego completado!';

  @override
  String memoryXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String memoryAccuracy(int percent) {
    return '$percent % de aciertos';
  }

  @override
  String memoryLeveledUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos subieron de nivel',
      one: '1 versículo subió de nivel',
    );
    return '$_temp0';
  }

  @override
  String get memoryGoalReached => '¡Meta diaria alcanzada!';

  @override
  String get memoryQuitTitle => '¿Salir del juego?';

  @override
  String get memoryQuitMessage => 'Se conserva la XP que ya ganaste.';

  @override
  String get memoryQuitAction => 'Salir';

  @override
  String get memoryKeepPlaying => 'Seguir jugando';

  @override
  String memoryHeartsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count corazones',
      one: 'Queda 1 corazón',
    );
    return '$_temp0';
  }

  @override
  String get memoryTypeFieldLabel => 'Primera letra de la siguiente palabra';

  @override
  String get memoryBlank => 'Hueco';

  @override
  String get memoryCorrect => 'Correcto';

  @override
  String get memoryNotQuite => 'No exactamente';

  @override
  String get memoryNothingToPlay => 'Aún no hay versículos para jugar aquí.';

  @override
  String get memoryUndo => 'Deshacer';
}
