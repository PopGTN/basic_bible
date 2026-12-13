// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get home => '主页';

  @override
  String get bible => '圣经';

  @override
  String get about => '关于';

  @override
  String get settings => '设置';

  @override
  String get aboutDescription => 'From Gravel Hill Bible 是一款免费的圣经阅读应用，支持笔记、标注、代祷清单、每日经文、分屏阅读，以及可选的 Google Drive 笔记和设置同步。本应用由 From Gravel Hill Enterprises（https://fromgravelhill.ca/）开发和维护，基于 PopGTN 创建的开源应用 Basic Bible。';

  @override
  String get language => '语言';

  @override
  String get theme => '主题';

  @override
  String get english => '英语';

  @override
  String get spanish => '西班牙语';

  @override
  String get french => '法语';

  @override
  String get german => '德语';

  @override
  String get menu => 'Extras';

  @override
  String get readerFootnotesTooltip => '查看脚注和参考资料';

  @override
  String get readerNotesTooltip => '查看个人笔记';

  @override
  String get savedNoteLabel => '已保存笔记';

  @override
  String get savedNotesLabel => '已保存笔记';

  @override
  String get openAction => '打开';

  @override
  String get editAction => '编辑';

  @override
  String get versionsTitle => '版本';

  @override
  String get searchTranslationsTooltip => '搜索译本';

  @override
  String get importBibleFileAction => '导入圣经文件';

  @override
  String get clearTranslationCacheAction => '清除译本缓存';

  @override
  String get clearTranslationCacheTitle => '清除译本缓存？';

  @override
  String get clearTranslationCacheDescription => '这将从本地应用存储中删除已下载的译本文件、导入的源文件快照和过时的译本注册条目。内置译本仍可使用。';

  @override
  String get clearCacheAction => '清除缓存';

  @override
  String get clearedTranslationCacheMessage => '译本缓存已清除。';

  @override
  String couldNotClearTranslationCache(Object error) {
    return '无法清除译本缓存：$error';
  }

  @override
  String get translationsFileTypeLabel => '圣经文件';

  @override
  String unableToLoadTranslations(Object error) {
    return '无法加载译本：$error';
  }

  @override
  String couldNotSwitchTranslation(Object error) {
    return '无法切换译本：$error';
  }

  @override
  String importedTranslationMessage(Object name) {
    return '已导入 $name。';
  }

  @override
  String importFailedMessage(Object error) {
    return '导入失败：$error';
  }

  @override
  String deleteTranslationTitle(Object name) {
    return '删除 $name？';
  }

  @override
  String get deleteImportedTranslationDescription => '这将从应用资料库和缓存中删除导入的圣经。磁盘上的原始文件不会被删除。';

  @override
  String get cancelAction => '取消';

  @override
  String get deleteAction => '删除';

  @override
  String deletedTranslationMessage(Object name) {
    return '已删除 $name。';
  }

  @override
  String couldNotDeleteTranslation(Object error) {
    return '无法删除译本：$error';
  }

  @override
  String removeDownloadedTranslationTitle(Object name) {
    return '移除 $name 的下载？';
  }

  @override
  String get removeDownloadedTranslationDescription => '这将从本地应用存储中删除已下载的圣经。它仍会作为可下载项保留在资料库中，以便日后重新下载。';

  @override
  String get removeAction => '移除';

  @override
  String removedLocalDownloadMessage(Object name) {
    return '已移除 $name 的本地下载。';
  }

  @override
  String couldNotRemoveDownload(Object error) {
    return '无法移除下载：$error';
  }

  @override
  String get moreActionsTooltip => '更多操作';

  @override
  String get deleteImportAction => '删除导入';

  @override
  String get removeDownloadAction => '移除下载';

  @override
  String get availableOfflineTooltip => '可离线使用';

  @override
  String get downloadTranslationTooltip => '下载译本';

  @override
  String get audioOptionsTooltip => '音频选项';

  @override
  String get bundledTranslationSource => '内置';

  @override
  String get downloadedTranslationSource => '已下载';

  @override
  String get downloadableTranslationSource => '可下载';

  @override
  String get importedTranslationSource => '已导入';

  @override
  String get importBibleTitle => '导入圣经';

  @override
  String unableToPrepareImport(Object error) {
    return '无法准备导入：$error';
  }

  @override
  String get translationDetailsTitle => '译本详情';

  @override
  String get translationDetailsDescription => '保存导入前，请设置名称、缩写、语言代码和描述。';

  @override
  String get translationNameLabel => '名称';

  @override
  String get translationNameHint => 'World English Bible';

  @override
  String get translationNameRequired => '请输入译本名称。';

  @override
  String get translationAbbreviationLabel => '缩写';

  @override
  String get translationAbbreviationHint => 'WEB';

  @override
  String get translationAbbreviationHelp => '用法与内置缩写（如 KJV 和 ASV）相同。';

  @override
  String get translationAbbreviationRequired => '请输入缩写。';

  @override
  String get translationAbbreviationTaken => '该缩写已被使用。';

  @override
  String get translationLanguageCodeLabel => '语言代码';

  @override
  String get translationLanguageCodeHint => 'zh';

  @override
  String get translationLanguageCodeHelp => '请使用简短代码，如 en、es、fr 或 de。';

  @override
  String get translationLanguageCodeRequired => '请输入语言代码。';

  @override
  String get translationDescriptionLabel => '描述';

  @override
  String get translationDescriptionHint => '从 my_local_bible.xml 或 my_translation.sqlite 导入';

  @override
  String get importingAction => '正在导入...';

  @override
  String get importTranslationAction => '导入译本';

  @override
  String detectedFormatLabel(Object format) {
    return '检测到的格式：$format';
  }

  @override
  String booksFoundLabel(int count) {
    return '找到的书卷：$count';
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
  String get languageFilterLabel => '语言';

  @override
  String get allLanguagesOption => '所有语言';

  @override
  String get selectLanguageTitle => '选择语言';

  @override
  String get readerFontTitle => '字体';

  @override
  String get readerFontSystemDefault => '系统默认';

  @override
  String get readerFontSectionDefault => '默认';

  @override
  String get readerFontSectionBundled => '应用自带';

  @override
  String get readerFontSectionImported => '你的字体';

  @override
  String get readerFontSectionInstalled => '本设备已安装';

  @override
  String get readerFontImportAction => '导入字体文件';

  @override
  String get readerFontImportHint => '选择 .ttf 或 .otf 文件';

  @override
  String get readerFontFileTypeLabel => '字体';

  @override
  String get readerFontRemoveTooltip => '移除字体';

  @override
  String readerFontRemoveTitle(Object fontName) {
    return '移除 $fontName？';
  }

  @override
  String get readerFontRemoveDescription => '导入的字体文件将从本设备中删除。';

  @override
  String get readerFontSearchHint => '搜索已安装的字体';

  @override
  String get readerFontNoInstalled => '未找到已安装的字体。';

  @override
  String readerFontNoMatches(Object query) {
    return '没有与“$query”匹配的字体。';
  }

  @override
  String get readerFontScanUnsupported => '此平台无法列出已安装的字体';

  @override
  String get readerFontScanUnsupportedHint => '请改为导入字体文件。';

  @override
  String readerFontImported(Object fontName) {
    return '已导入 $fontName。';
  }

  @override
  String readerFontLoadFailed(Object fontName) {
    return '无法加载 $fontName。';
  }

  @override
  String get readerFontUnsupportedType => '只能导入 .ttf 和 .otf 字体文件。';

  @override
  String get readerFontNotAFont => '该文件似乎不是有效的字体。';

  @override
  String get readerFontUnloadable => '无法加载该字体文件。';

  @override
  String get readerFontImportFailed => '无法导入该字体。';

  @override
  String readerFontDeleteFailed(Object fontName) {
    return '无法移除 $fontName。';
  }

  @override
  String get readerFontPreviewSample => '起初，神创造天地。';

  @override
  String get readerDecreaseTextSize => '减小文字';

  @override
  String get readerIncreaseTextSize => '增大文字';

  @override
  String get readerLineSpacingTitle => '行距';

  @override
  String get readerLineSpacingCompact => '紧凑';

  @override
  String get readerLineSpacingNormal => '标准';

  @override
  String get readerLineSpacingRelaxed => '宽松';

  @override
  String get readerLineSpacingLoose => '很宽';

  @override
  String get translationAboutAction => '关于此译本';

  @override
  String get translationRightsLicenseLabel => '许可';

  @override
  String get translationRightsNoticeLabel => '版权声明';

  @override
  String get translationRightsPermissionsLabel => '权限';

  @override
  String get translationRightsPublicDomain => '公有领域';

  @override
  String get translationRightsViewLicense => '查看许可';

  @override
  String get translationRightsSourceLabel => '官方来源';

  @override
  String get translationRightsNotesAction => '完整许可说明';

  @override
  String get translationRightsDownloadNotPermitted => '版权方不允许在应用内下载此译本。';

  @override
  String get translationRightsUnknown => '此译本没有可用的版权或许可信息。';

  @override
  String get translationRightsUnknownImported => '此译本是您从文件导入的，应用没有它的版权或许可信息。请确认您有权使用它。';

  @override
  String get searchBibleHint => '搜索圣经';

  @override
  String get clearAction => '清除';

  @override
  String get searchTypePrompt => '输入要搜索的字词或短语。';

  @override
  String searchFailed(Object error) {
    return '搜索失败：$error';
  }

  @override
  String get searchNoResults => '未找到经文。';

  @override
  String searchResultsCapped(int limit) {
    return '仅显示前 $limit 节经文。添加更多字词以缩小范围。';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 节经文',
    );
    return '$_temp0';
  }

  @override
  String get searchScopeAll => '整本圣经';

  @override
  String get searchScopeOldTestament => '旧约';

  @override
  String get searchScopeNewTestament => '新约';

  @override
  String get searchScopeCurrentBook => '本卷书';

  @override
  String get searchScopeCurrentChapter => '本章';

  @override
  String get splitViewTooltip => '分屏视图';

  @override
  String get closeSplitViewTooltip => '关闭分屏视图';

  @override
  String get paneTranslationTooltip => '此窗格的译本';

  @override
  String couldNotLoadTranslation(Object error) {
    return '无法加载此译本：$error';
  }

  @override
  String get chapterNotFound => '未找到该章';

  @override
  String get noteDateFieldModified => '最后修改';

  @override
  String get noteDateFieldCreated => '创建时间';

  @override
  String get noteDateRangeAny => '任何时间';

  @override
  String get noteDateRangeToday => '今天';

  @override
  String get noteDateRangePastWeek => '过去一周';

  @override
  String get noteDateRangePastMonth => '过去一个月';

  @override
  String get noteDateRangePastYear => '过去一年';

  @override
  String get noteTypeNote => '笔记';

  @override
  String get noteTypeHighlightOnly => '仅高亮';

  @override
  String get notesDateButton => '日期';

  @override
  String get notesDateButtonCreated => '日期：创建时间';

  @override
  String notesDateCreatedRange(Object range) {
    return '创建时间：$range';
  }

  @override
  String get notesDateShowSection => '显示';

  @override
  String get notesDateSortSection => '按日期（最新优先）';

  @override
  String get linkedVersesTitle => '关联经文';

  @override
  String get showLessAction => '收起';

  @override
  String showAllCountAction(int count) {
    return '显示全部（+$count）';
  }

  @override
  String get readFrontMatterAction => '阅读';

  @override
  String get boldWordsOfJesusTitle => '耶稣的话加粗';

  @override
  String get boldWordsOfJesusSubtitle => '除红色外，还以粗体显示耶稣的话。默认关闭，与大多数红字版圣经一致。';

  @override
  String get openSourceLicensesTitle => '开源许可';

  @override
  String get openSourceLicensesSubtitle => '本应用使用的库和代码';

  @override
  String get exportTranslationHelp => '导出存储在此设备上的译本的 SQLite 文件。请先在“译本”中下载译本再导出。';

  @override
  String get noDownloadedTranslationsToExport => '没有可导出的已下载译本。';

  @override
  String get downloadNotificationChannelName => '圣经下载';

  @override
  String get downloadNotificationChannelDescription => '圣经译本下载进度';

  @override
  String get downloadNotificationStarting => '正在开始…';

  @override
  String get downloadNotificationInstalling => '正在安装…';

  @override
  String downloadNotificationProgressTitle(Object name) {
    return '正在下载 $name';
  }

  @override
  String downloadNotificationDoneTitle(Object name) {
    return '$name 已下载';
  }

  @override
  String get downloadNotificationDoneBody => '可离线阅读。';

  @override
  String get downloadNotificationFailedTitle => '下载失败';

  @override
  String downloadNotificationFailedBody(Object name) {
    return '无法下载 $name。';
  }

  @override
  String get playAudioTooltip => '播放音频';

  @override
  String get splitFollowMainTitle => '分屏打开时跳到当前章节';

  @override
  String get splitFollowMainSubtitle => '每次打开分屏时，第二个窗格从主阅读器所在的章节开始。默认关闭：窗格会停留在你离开的位置，直到重新启动应用。';

  @override
  String get searchTooltip => '搜索';

  @override
  String get readerOptionsTooltip => '阅读选项';

  @override
  String get relatedContentAction => '相关内容';

  @override
  String get fontsAndSettingsAction => '字体与设置';

  @override
  String get continuousScrollingTitle => '连续滚动';

  @override
  String get documentModeTitle => '文档模式';

  @override
  String get showNotesAcrossTranslationsTitle => '在其他译本中显示笔记';

  @override
  String get allSettingsAction => '所有设置';

  @override
  String get retryAction => '重试';

  @override
  String get addNoteAction => '添加笔记';

  @override
  String get viewAction => '查看';

  @override
  String get crossReferencesTitle => '交叉引用';

  @override
  String get noCrossReferences => '此经文没有交叉引用。';

  @override
  String couldNotParseReference(Object label) {
    return '无法解析引用：$label';
  }

  @override
  String get currentTranslationLabel => '当前译本';

  @override
  String get backToDetailsAction => '返回详情';

  @override
  String get backToNoteAction => '返回笔记';

  @override
  String readerErrorMessage(Object error) {
    return '错误：$error';
  }

  @override
  String failedToLoadBible(Object error) {
    return '无法加载圣经：$error';
  }

  @override
  String get shareTextCopied => '已复制，并附上这些经文的链接。';

  @override
  String get highlightAction => '高亮';

  @override
  String get noteAction => '笔记';

  @override
  String get copyAction => '复制';

  @override
  String get shareAction => '分享';

  @override
  String get noteHighlightsEditedFromNote => '笔记的高亮需在笔记中编辑。';

  @override
  String get previewUnavailable => '此引用无法预览。';

  @override
  String get openInBibleAction => '在圣经中打开';

  @override
  String get previousChapterTooltip => '上一章';

  @override
  String get nextChapterTooltip => '下一章';

  @override
  String get sourceDetailsTitle => '来源详情';

  @override
  String get quoteSpeakerLabel => '说话者';

  @override
  String get lemmaLabel => '词元';

  @override
  String get morphologyLabel => '词法';

  @override
  String get translationNotAvailable => '译本不可用。';

  @override
  String get currentTranslationNotAvailable => '当前译本不可用。';

  @override
  String get saveNoteFailed => '笔记保存失败，请重试。';

  @override
  String get saveAction => '保存';

  @override
  String get noteFieldLabel => '笔记';

  @override
  String get noteFieldHint => '在此写下你的笔记。';

  @override
  String get primaryVerseTitle => '主经文';

  @override
  String get removeVerseTitle => '移除经文？';

  @override
  String get addVerseAction => '添加经文';

  @override
  String get connectedHighlightTitle => '关联高亮';

  @override
  String get noneOption => '无';

  @override
  String get connectedHighlightDescription => '此笔记会在其主经文上保留关联高亮。';

  @override
  String get labelsFieldLabel => '标签';

  @override
  String get labelsFieldHint => '添加标签';

  @override
  String get onlyStandaloneHighlightsRemovable => '此处只能移除独立高亮。如需更改笔记的高亮，请编辑该笔记。';

  @override
  String noteVerseLimit(int count) {
    return '笔记一次最多可关联 $count 节经文。请选择更小的范围。';
  }

  @override
  String get deleteAnnotationTitle => '删除？';

  @override
  String get deleteAnnotationDescription => '此笔记或高亮将被永久删除。';

  @override
  String get noReferenceHistory => '暂无引用历史。';

  @override
  String get recentReferencesTitle => '最近的引用';

  @override
  String get referencesTitle => '经文位置';

  @override
  String get historyTooltip => '历史';

  @override
  String get searchBooksHint => '搜索书卷';

  @override
  String get chaptersLabel => '章';

  @override
  String goToReference(Object reference) {
    return '前往 $reference';
  }

  @override
  String versesInChapter(Object chapter) {
    return '第 $chapter 章的经文';
  }

  @override
  String get keepOneTranslationMessage => '此设备上必须至少保留一个译本。请先下载或导入其他译本，再移除此译本。';

  @override
  String get hymnsTab => '诗歌';

  @override
  String get hymnSearchHint => '编号、标题、歌词或作者';

  @override
  String get hymnSortTooltip => '排序';

  @override
  String get hymnSortNumber => '按编号';

  @override
  String get hymnSortAlphabetical => '按字母';

  @override
  String get hymnFavoritesOnly => '显示收藏';

  @override
  String get hymnShowAll => '显示全部诗歌';

  @override
  String get hymnCountLabel => '诗歌数';

  @override
  String get hymnNoResults => '没有符合搜索的诗歌。';

  @override
  String get hymnNoFavorites => '还没有收藏。点击诗歌旁的星标即可收藏。';

  @override
  String get hymnPickHint => '选择一首诗歌在此阅读。';

  @override
  String get hymnalLoadError => '无法打开这本诗歌本。';

  @override
  String get hymnChorusLabel => '副歌';

  @override
  String get hymnOptionalChorus => '可选副歌';

  @override
  String get hymnOptionalVerse => '可选段落';

  @override
  String get hymnAddFavorite => '加入收藏';

  @override
  String get hymnRemoveFavorite => '取消收藏';

  @override
  String get hymnCopied => '已复制诗歌';

  @override
  String get hymnPrint => '打印';

  @override
  String get hymnPrevious => '上一首';

  @override
  String get hymnNext => '下一首';

  @override
  String get hymnDisplaySettings => '显示设置';

  @override
  String get hymnTextSize => '文字大小';

  @override
  String get hymnChorusEveryVerse => '每段后显示副歌';

  @override
  String get hymnChorusEveryVerseSubtitle => '关闭时，副歌只在第 1 段后出现一次，与印刷版相同。';

  @override
  String get hymnShowDetails => '显示作者、格律和曲调';

  @override
  String get hymnShowOptional => '显示可选段落和副歌';

  @override
  String get hymnAboutBook => '关于本书';

  @override
  String get hymnReportConcern => '报告版权问题';

  @override
  String get hymnReportUnavailable => '无法打开报告页面，请稍后再试。';

  @override
  String get hymnalPublisher => '出版社';

  @override
  String get hymnalEdition => '版本';

  @override
  String get hymnalIsbn => 'ISBN';

  @override
  String get hymnalCopyright => '版权';

  @override
  String get hymnalPermission => '授权';

  @override
  String get hymnalSource => '来源';

  @override
  String get hymnalSourceBundled => '随应用提供';

  @override
  String get hymnalSourceImported => '从本设备上的文件导入';

  @override
  String hymnalSourceRepository(String source) {
    return '下载自 $source';
  }

  @override
  String get hymnalSourceBundledShort => '内置';

  @override
  String get hymnalSourceImportedShort => '已导入';

  @override
  String get hymnalSourceRepositoryShort => '已下载';

  @override
  String get hymnalThirdPartyNotice => '本书并非随应用提供，其版权由提供者负责。';

  @override
  String get hymnalLibraryTitle => '诗歌本';

  @override
  String get hymnalManageBooks => '管理诗歌本';

  @override
  String get hymnalInstalledSection => '本设备上';

  @override
  String get hymnalAvailableSection => '可从资源库获取';

  @override
  String get hymnalImportFile => '导入诗歌本文件';

  @override
  String get hymnalImportSubtitle => '诗歌本 JSON 文件（.json 或 .json.gz）';

  @override
  String hymnalImported(String title) {
    return '已添加“$title”';
  }

  @override
  String hymnalImportFailed(String error) {
    return '无法导入：$error';
  }

  @override
  String get hymnalOpenBook => '打开';

  @override
  String hymnalDeleteTitle(String title) {
    return '移除“$title”？';
  }

  @override
  String get hymnalDeleteMessage => '本书将从此设备移除。你的收藏会保留，以便再次添加时使用。';

  @override
  String get hymnalNoRepoBooks => '你的资源库暂时没有可用的诗歌本。';

  @override
  String get hymnalDownload => '下载';

  @override
  String get hymnalDownloaded => '已安装';

  @override
  String get hymnalNotDownloadable => '仅列出——不提供下载';

  @override
  String hymnalDownloadFailed(String error) {
    return '下载失败：$error';
  }

  @override
  String get manageRepositories => '管理资源库';

  @override
  String get manageRepositoriesSubtitle => '诗歌本的下载来源';

  @override
  String get repositoriesTitle => '资源库';

  @override
  String get repositoriesIntro => '资源库列出可下载的诗歌本。官方资源库由本应用开发者维护，其他资源库由第三方维护。';

  @override
  String get repositoryOfficial => '官方';

  @override
  String get repositoryAdd => '添加资源库';

  @override
  String get repositoryUrlLabel => '资源库地址（https://…）';

  @override
  String get repositoryCheck => '检查';

  @override
  String repositoryAdded(String name) {
    return '已添加“$name”';
  }

  @override
  String repositoryAddFailed(String error) {
    return '无法添加资源库：$error';
  }

  @override
  String get repositoryRefresh => '刷新';

  @override
  String get repositoryRemove => '移除';

  @override
  String repositoryRemoveTitle(String name) {
    return '移除“$name”？';
  }

  @override
  String get repositoryRemoveMessage => '从该资源库下载的诗歌本也将从此设备移除。';

  @override
  String get repositoryLoadFailed => '暂时无法加载此资源库。';

  @override
  String repositoryMaintainer(String name) {
    return '维护者：$name';
  }

  @override
  String get repositoryOwnerNote => '资源库所有者说明：';

  @override
  String get repositoryDisclaimerTitle => '第三方资源库';

  @override
  String get repositoryDisclaimerBody => '此资源库由第三方维护，而非本应用开发者。我们不托管、不审核也不分发其内容，也无法确认其所有者是否有权分享。你需要对自己下载的内容负责。如需报告某本书的版权问题，请在该书的“关于本书”页面使用“报告版权问题”，它会联系资源库所有者。';

  @override
  String get repositoryDisclaimerAccept => '我了解此内容并非由本应用提供';

  @override
  String get legalTitle => '法律声明与删除请求';

  @override
  String get legalSubtitle => '内容权利、第三方来源以及如何申请删除';

  @override
  String get legalBundledHeading => '随应用提供的内容';

  @override
  String get legalBundledBody => '随应用提供的诗歌本已获得出版社授权分发。每本书的版权与授权声明显示在其“关于本书”页面，并会附在你复制、分享或打印的每首诗歌中。';

  @override
  String get legalThirdPartyHeading => '第三方资源库';

  @override
  String get legalThirdPartyBody => '你自行添加的资源库由他人维护。本应用开发者不托管、不审核也不分发其内容，也不保证其所有者有权分享。有关这些内容的请求请联系资源库所有者，联系方式显示在每本书的“关于本书”页面。';

  @override
  String get legalImportedHeading => '你导入的文件';

  @override
  String get legalImportedBody => '导入的文件只保存在你的设备上，应用不会分享它们。请只导入你有权使用的文件。';

  @override
  String get legalTakedownHeading => '删除请求';

  @override
  String get legalTakedownBody => '如果你拥有随应用提供或官方资源库中内容的权利并希望将其删除，请发送删除请求。请注明书名和诗歌编号、你拥有的作品以及联系方式。请求确认后，内容将从官方资源库撤下，被撤下的书会在应用下次刷新资源库时从设备中移除。';

  @override
  String get legalReportButton => '发送删除请求';

  @override
  String hymnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首诗歌',
    );
    return '$_temp0';
  }

  @override
  String get repositoryGuide => '资源库如何运作，以及如何创建自己的资源库';

  @override
  String get hymnalNameTitle => '为这本诗歌本命名';

  @override
  String get hymnalNameLabel => '名称';

  @override
  String get hymnalNameRequired => '请输入名称';

  @override
  String get hymnalShortNameLabel => '简称（可选）';

  @override
  String get hymnalShortNameHelper => '显示在诗歌页顶部，例如 BHB';

  @override
  String get hymnalImportAction => '导入';

  @override
  String hymnalImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 首诗歌。',
    );
    return '$_temp0';
  }

  @override
  String get hymnalImportReplaces => '本设备上已有这本书。导入会替换它，你的收藏会保留。';

  @override
  String get hymnalRename => '重命名';

  @override
  String get hymnalRenameAction => '保存';

  @override
  String get hymnalImportGuide => '如何导入';

  @override
  String get hymnalMakeGuide => '制作自己的诗歌本文件';

  @override
  String get linkOpenFailed => '无法打开链接。';

  @override
  String get reportChooseRoute => '你想如何发送？';

  @override
  String reportByEmail(String email) {
    return '发送邮件至 $email';
  }

  @override
  String get reportByEmailSubtitle => '私密。会打开你的邮件应用。';

  @override
  String get reportByGitHub => '在 GitHub 上提交问题';

  @override
  String get reportByGitHubSubtitle => '公开：任何人都能看到。需要 GitHub 账号。';

  @override
  String reportNoEmailApp(String email) {
    return '没有打开邮件应用。请写信至 $email。';
  }

  @override
  String get hymnTextSmaller => '缩小文字';

  @override
  String get hymnTextLarger => '放大文字';

  @override
  String get hymnOpenOnNumber => '输入编号时直接打开诗歌';

  @override
  String get hymnOpenOnNumberSubtitle => '在搜索框输入 122 会打开第 122 首。如果有更长的编号以相同数字开头（12 → 120–129），会在短暂停顿后打开。';

  @override
  String get settingsAppStartup => '应用启动';

  @override
  String get settingsOpenBibleTabTitle => '默认打开圣经标签页';

  @override
  String get settingsOpenBibleTabSubtitle => '打开应用时直接进入圣经页面，而不是主页标签页。';

  @override
  String get settingsBibleViewerSection => '圣经阅读器';

  @override
  String get settingsShowIntroductionsTitle => '显示简介';

  @override
  String get settingsShowIntroductionsSubtitle => '在有的情况下显示各卷简介和前言部分。';

  @override
  String get settingsBoldDivineNameTitle => '加粗神的名字（耶和华）';

  @override
  String get settingsBoldDivineNameSubtitle => '以粗体显示神的名字（耶和华 / Yahweh）。默认关闭——如果您的译本标注了该名字，可以开启。';

  @override
  String get settingsUnderlineProperNamesTitle => '为专有名词加下划线';

  @override
  String get settingsUnderlineProperNamesSubtitle => '当原文标注专有名词时，为其加下划线。';

  @override
  String get settingsHighlightStrongsTitle => '高亮显示斯特朗词汇';

  @override
  String get settingsHighlightStrongsSubtitle => '为原文关联了斯特朗编号或其他词汇标签的词加下划线并着色。默认关闭。';

  @override
  String get settingsBracketAdditionsTitle => '用方括号标出译者添加的词';

  @override
  String get settingsBracketAdditionsSubtitle => '将译者添加的词显示在 [方括号] 中。如果您只想使用斜体，请关闭此项。';

  @override
  String get settingsSourceBoldTitle => '使用原文的粗体样式';

  @override
  String get settingsSourceBoldSubtitle => '遵循原文格式中的粗体强调，例如关键词和明确标为粗体的文字。';

  @override
  String get settingsSourceDetailsTitle => '显示原文详情';

  @override
  String get settingsSourceDetailsSubtitle => '在经文详情页中显示斯特朗编号、词元、词形变化和引文说话者等研读信息。默认关闭。';

  @override
  String get settingsVerseSelectorTitle => '启用经文选择器';

  @override
  String get settingsVerseSelectorSubtitle => '允许经文选择器继续选择到具体经节，而不只是选择章。默认关闭。';

  @override
  String get settingsNotesSection => '笔记';

  @override
  String get settingsConfirmUnlinkTitle => '移除关联经文前先确认';

  @override
  String get settingsConfirmUnlinkSubtitle => '将经文与笔记取消关联前显示确认对话框。';

  @override
  String get showNotesAcrossTranslationsSubtitle => '即使笔记和高亮是在阅读其他译本时保存的，也在该经节上显示。默认关闭。';

  @override
  String get settingsAdvancedTitle => '高级';

  @override
  String get settingsAdvancedSubtitle => '开发者工具——导出译本数据库';

  @override
  String get advancedWarning => '这些工具仅用于开发和调试。导出的数据库文件包含已解析的圣经内容——分享之前，请确认您有权再分发该译本。';

  @override
  String get advancedCatalogUrlSaved => '译本目录网址已保存。';

  @override
  String get advancedCatalogUrlReset => '译本目录网址已恢复为默认值。';

  @override
  String advancedCouldNotSaveCatalog(Object error) {
    return '无法保存目录网址：$error';
  }

  @override
  String advancedCouldNotResetCatalog(Object error) {
    return '无法重置目录网址：$error';
  }

  @override
  String get advancedExportHeading => '导出译本数据库';

  @override
  String get advancedWebExportNotice => '网页版可以读取并缓存译本，但目前还不能导出缓存的数据库文件。';

  @override
  String advancedFailedToLoadTranslations(Object error) {
    return '加载译本失败：$error';
  }

  @override
  String get advancedCatalogTitle => '译本目录网址';

  @override
  String get advancedCatalogDescription => '覆盖用于加载可用译本的远程 JSON 目录。留空或点按“重置”即可恢复为内置的默认来源。';

  @override
  String get advancedCatalogUrlLabel => '目录网址';

  @override
  String get advancedCatalogUsingDefault => '正在使用内置的默认目录地址。';

  @override
  String get advancedCatalogUsingCustom => '正在使用自定义目录地址。';

  @override
  String advancedCatalogDefaultLabel(Object url) {
    return '默认：$url';
  }

  @override
  String get advancedResetToDefault => '恢复默认';

  @override
  String get advancedCatalogUrlInvalid => '请输入完整网址，例如 https://example.com/catalog.json';

  @override
  String get advancedCatalogUrlNeedsHttps => '目录网址必须使用 https://（仅 localhost 允许使用 http://）。';

  @override
  String advancedExportCompleted(Object name) {
    return '已完成导出 $name。';
  }

  @override
  String advancedExportFailed(Object error) {
    return '导出失败：$error';
  }

  @override
  String get exportAction => '导出';

  @override
  String get syncTitle => '同步';

  @override
  String get syncUnavailableOnWeb => '浏览器中无法使用 Google 同步';

  @override
  String get syncUnavailableOnWebHint => '请使用手机或桌面应用来同步笔记。';

  @override
  String get syncNotConfigured => '此版本未配置 Google 同步';

  @override
  String get syncNotConfiguredHint => '缺少 OAuth 客户端 ID——请参阅 docs/google_sync_setup.md。';

  @override
  String get syncSignInTitle => '使用 Google 登录';

  @override
  String get syncSignInSubtitle => '将笔记、高亮、祷告清单和设置备份到您自己的 Google 云端硬盘，并连同阅读位置在您的各台设备之间同步。';

  @override
  String get syncModeTitle => '同步模式';

  @override
  String get syncModeDescription => '自动模式会在您更改笔记、祷告清单或设置后、打开应用时以及离开应用时同步。手动模式仅在您点按“立即同步”时同步。';

  @override
  String syncContinueReading(Object place) {
    return '要从您的另一台设备继续阅读$place吗？';
  }

  @override
  String get syncContinueReadingAction => '打开';

  @override
  String get syncModeAutomatic => '自动';

  @override
  String get syncModeManual => '手动';

  @override
  String get syncSyncing => '正在同步…';

  @override
  String get syncNotSyncedYet => '尚未同步';

  @override
  String syncLastSynced(Object when) {
    return '上次同步：$when';
  }

  @override
  String get syncJustNow => '刚刚';

  @override
  String syncMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String syncHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String get syncChooseTitle => '选择要同步的内容';

  @override
  String get syncChooseEverything => '全部';

  @override
  String syncChooseSome(int count, int total) {
    return '$total 项中的 $count 项';
  }

  @override
  String get syncChooseNothing => '无';

  @override
  String get syncEverythingTitle => '同步所有内容';

  @override
  String get syncEverythingSubtitle => '也包括以后版本新增的同步内容。';

  @override
  String get syncTypeNotes => '笔记和高亮';

  @override
  String get syncTypeNotesSubtitle => '你的笔记、高亮及其关联的经文';

  @override
  String get syncTypePrayerList => '祷告清单';

  @override
  String get syncTypePrayerListSubtitle => '祷告清单上的名字和代祷事项';

  @override
  String get syncTypeSettings => '设置';

  @override
  String get syncTypeSettingsSubtitle => '主题、语言和经文显示方式';

  @override
  String get syncTypeReadingPosition => '阅读位置';

  @override
  String get syncTypeReadingPositionSubtitle => '在另一台设备上提示从上次停下的地方继续阅读';

  @override
  String get syncChooseFooter => '这些选择仅适用于此设备。关闭某一项后，此设备将不再同步它；Google 云端硬盘中已有的副本会保留，关闭期间的更改会在重新开启时同步。';

  @override
  String get syncTypeHymnFavorites => '收藏的诗歌';

  @override
  String get syncTypeHymnFavoritesSubtitle => '你在各本诗歌本中加星标的诗歌';

  @override
  String get syncTypeHymnBooks => '诗歌本';

  @override
  String get syncTypeHymnBooksSubtitle => '你拥有哪些诗歌本。来自资源库的诗歌本会在你的其他设备上提供下载';

  @override
  String get syncTypeImportedHymnBooks => '导入的诗歌本文件';

  @override
  String get syncTypeImportedHymnBooksSubtitle => '同时把你从文件导入的诗歌本复制到你的 Google 云端硬盘，方便其他设备下载。请只同步你有权复制的诗歌本。';

  @override
  String get deleteDataTitle => '删除你的数据';

  @override
  String get deleteDataEntrySubtitle => '从此设备或你的 Google 云端硬盘中移除笔记、清单和其他数据';

  @override
  String get deleteDataWhat => '要删除的内容';

  @override
  String get deleteDataWhere => '位置';

  @override
  String get deleteDataHymnBooksHint => '下载和导入的诗歌本及其同步文件。内置诗歌本会保留。';

  @override
  String get deleteDataSettingsHint => '在此设备上，设置会恢复为默认值。';

  @override
  String get deleteDataOnDevice => '此设备';

  @override
  String get deleteDataOnDrive => 'Google 云端硬盘';

  @override
  String get deleteDataBoth => '两者';

  @override
  String get deleteDataOnDeviceHint => 'Google 云端硬盘中的副本会保留。此设备将停止同步这些内容，否则下次同步会把它们恢复。';

  @override
  String get deleteDataOnDriveHint => '此设备保留其数据。此设备将停止同步这些内容，否则下次同步会重新上传。';

  @override
  String get deleteDataBothHint => '将从此处和你的 Google 云端硬盘中删除。仍在同步这些内容的其他设备会重新上传它们自己的副本；请在那些设备上也删除或关闭同步。';

  @override
  String get deleteDataSignedOutHint => '你尚未登录，因此只能删除此设备上的数据。';

  @override
  String get deleteDataAction => '删除';

  @override
  String get deleteDataConfirmTitle => '删除这些数据？';

  @override
  String deleteDataConfirmBody(String items, String place) {
    return '将从$place删除：$items。此操作无法撤销。';
  }

  @override
  String get deleteDataDone => '已删除。';

  @override
  String deleteDataFailed(String error) {
    return '未能全部删除：$error';
  }

  @override
  String get hymnalFromOtherDevicesSection => '来自你的其他设备';

  @override
  String get hymnalImportedOnOtherDevice => '在另一台设备上导入';

  @override
  String get hymnalRemoveFromList => '从列表中移除';

  @override
  String get syncNowAction => '立即同步';

  @override
  String get signOutAction => '退出登录';

  @override
  String get noteStorageTitle => '笔记存储';

  @override
  String get noteStorageCalculating => '正在计算本地笔记数据库的大小…';

  @override
  String noteStorageCounts(int active, int deleted) {
    return '$active 条有效 • $deleted 条删除标记';
  }

  @override
  String get purgeDeletedNotesTitle => '清除旧的已删除笔记';

  @override
  String get purgeDeletedNotesSubtitle => '清除超过 30 天的删除标记，在不删除有效笔记的情况下保持存储整洁。';

  @override
  String get resetNotesTitle => '重置所有已保存的笔记';

  @override
  String get resetNotesSubtitle => '清除此设备上的所有笔记和高亮。';

  @override
  String get exportNotesTitle => '导出笔记';

  @override
  String get exportNotesSubtitle => '将所有笔记和高亮保存为 SQLite 备份文件。';

  @override
  String get importNotesTitle => '导入笔记';

  @override
  String get importNotesSubtitle => '合并备份文件中的笔记。不会覆盖较新的本地修改。';

  @override
  String get notAvailableInBrowser => '浏览器中不可用。';

  @override
  String get notesExportedMessage => '笔记已导出。';

  @override
  String notesExportFailedMessage(Object error) {
    return '导出失败：$error';
  }

  @override
  String notesImportAllUpToDate(int total) {
    return '导入完成——全部 $total 条笔记都已是最新。';
  }

  @override
  String notesImportApplied(int applied, int total) {
    return '已导入 $applied / $total 条笔记。';
  }

  @override
  String notesImportAppliedWithUpToDate(int applied, int total, int upToDate) {
    return '已导入 $applied / $total 条笔记（$upToDate 条已是最新）。';
  }

  @override
  String notesCleanupRemoved(int count) {
    return '已清除 $count 条旧的已删除笔记。';
  }

  @override
  String get notesCleanupNothing => '目前没有需要清理的旧的已删除笔记。';

  @override
  String notesCleanupFailed(Object error) {
    return '清理失败：$error';
  }

  @override
  String get notesResetDialogTitle => '重置所有笔记？';

  @override
  String get notesResetDialogSignedIn => '这只会删除此设备上保存的所有笔记和高亮。已同步到 Google 云端硬盘的笔记会在下次同步时重新下载——如要让此设备保持为空，请先退出登录。';

  @override
  String get notesResetDialogLocal => '这将永久删除此设备上保存的所有笔记和高亮。';

  @override
  String get deleteAllAction => '全部删除';

  @override
  String get notesAllDeletedMessage => '已从此设备删除所有笔记。';

  @override
  String notesResetFailed(Object error) {
    return '重置失败：$error';
  }

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSoft => '柔和';

  @override
  String get themeBlack => '纯黑';

  @override
  String get themeWhite => '纯白';

  @override
  String get themeBlue => '蓝色';

  @override
  String get themeRed => '红色';

  @override
  String get bibleLoadErrorParse => '解析圣经文件时出错。请尝试其他译本或联系支持人员。';

  @override
  String get bibleLoadErrorOpenForSession => '为本次会话打开圣经文件时出错。';

  @override
  String get bibleLoadErrorImport => '导入圣经文件时出错。请确认所选文件是有效的 XML 圣经或导出的 SQLite 译本数据库。';

  @override
  String get bibleLoadErrorLoad => '加载圣经时出错。请尝试其他译本或联系支持人员。';

  @override
  String get readerSortAlphabeticallyTooltip => '按字母顺序排序';

  @override
  String get readerSortCanonicalTooltip => '按正典顺序显示';

  @override
  String get pickChapterPrompt => '请选择章。';

  @override
  String get pickChapterOrVersePrompt => '请选择章，也可以选择具体经节。';

  @override
  String savedAnnotationsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已保存的批注',
    );
    return '$_temp0';
  }

  @override
  String get savedHighlightLabel => '已保存的高亮';

  @override
  String versesSelectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $count 节经文',
    );
    return '$_temp0';
  }

  @override
  String get savedNoteBadge => '已保存的笔记';

  @override
  String get savedHighlightBadge => '已保存的高亮';

  @override
  String get verseCopiedMessage => '经文已复制。';

  @override
  String highlightSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已为 $count 节经文保存高亮。',
    );
    return '$_temp0';
  }

  @override
  String highlightRemovedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已移除高亮。',
    );
    return '$_temp0';
  }

  @override
  String get introductionLabel => '简介';

  @override
  String get strongsLabel => '斯特朗编号';

  @override
  String get strongsHebrew => '希伯来文';

  @override
  String get strongsGreek => '希腊文';

  @override
  String get strongsPronunciation => '读音';

  @override
  String get strongsOrigin => '词源';

  @override
  String get strongsDefinition => '释义';

  @override
  String get strongsKjvUsage => 'KJV 译法';

  @override
  String get strongsFindVerses => '查找所有经节';

  @override
  String get strongsWordsTitle => '斯特朗词汇';

  @override
  String get strongsWordsHint => '点按词语即可查询。';

  @override
  String get strongsLexiconCredit => '斯特朗词典文本（James Strong，1890/1894）属于公有领域，由 OpenScriptures、David Troidl、David Instone-Brewer 和 Ulrik Petersen 整理为电子版。';

  @override
  String strongsNoEntry(String id) {
    return '没有 $id 的词典条目。';
  }

  @override
  String strongsConcordanceTitle(String id) {
    return '含斯特朗编号 $id 的经节';
  }

  @override
  String get settingsBookNamesTitle => '书卷名称';

  @override
  String get settingsBookNamesSubtitle => '选择圣经各卷名称的来源。';

  @override
  String get bookNamesFromTranslation => '来自译本';

  @override
  String get bookNamesAppLanguage => '应用语言';

  @override
  String get bookNamesBoth => '两者都显示';

  @override
  String get noteDetailsTitle => '笔记详情';

  @override
  String get highlightDetailsTitle => '高亮详情';

  @override
  String get openInReaderAction => '在阅读器中打开';

  @override
  String get newNoteTitle => '新建笔记';

  @override
  String get editNoteTitle => '编辑笔记';

  @override
  String removeVerseDescription(Object reference) {
    return '$reference 将与此笔记取消关联。';
  }

  @override
  String translationNotInstalledOpeningIn(Object translation, Object fallback) {
    return '未安装“$translation”。将在 $fallback 中打开。';
  }

  @override
  String translationNotInstalledOpeningCurrent(Object translation) {
    return '未安装“$translation”。将在当前译本中打开。';
  }

  @override
  String get couldNotOpenReferenceMessage => '无法打开经文引用。';

  @override
  String get notesEmptyMessage => '还没有已保存的笔记或高亮。请在阅读器中选择一节经文来创建。';

  @override
  String get notesNoMatchMessage => '没有符合搜索或筛选条件的笔记。';

  @override
  String get clearFiltersAction => '清除筛选';

  @override
  String get deleteNoteDescription => '此笔记及其所有关联经文将被永久删除。';

  @override
  String get failedToDeleteNote => '无法删除笔记。';

  @override
  String failedToLoadNotes(Object error) {
    return '加载笔记失败：$error';
  }

  @override
  String get notesTitle => '笔记';

  @override
  String get searchNotesTooltip => '搜索笔记';

  @override
  String get searchNotesHint => '搜索笔记、标签或经文，例如约翰福音 3:16';

  @override
  String get filterTypeLabel => '类型';

  @override
  String get filterTranslationLabel => '译本';

  @override
  String get filterTagsLabel => '标签';

  @override
  String downloadOnlyHttps(Object scheme) {
    return '下载必须使用 https://（收到的是“$scheme://”）。';
  }

  @override
  String downloadTooLarge(int limit) {
    return '文件超过了 $limit MB 的下载上限。';
  }

  @override
  String downloadExceededLimit(int limit) {
    return '下载超过了 $limit MB 的上限，已中止。';
  }

  @override
  String get downloadTimedOut => '已超时。请检查您的网络连接后重试。';

  @override
  String downloadRequestFailed(Object error) {
    return '请求失败：$error';
  }

  @override
  String get downloadIntegrityFailed => '下载的文件未通过完整性校验（SHA-256 不匹配）。文件可能已损坏或被篡改——请重试。';

  @override
  String translationNotFoundMessage(Object id) {
    return '找不到译本 $id。';
  }

  @override
  String get onlyImportedCanBeDeleted => '只能删除导入的译本。';

  @override
  String get importedMustBeDeleted => '导入的译本需要删除，而不是作为下载内容移除。';

  @override
  String get bundledCannotBeRemoved => '内置译本无法移除。';

  @override
  String get importFileMissing => '所选的圣经文件不存在。';

  @override
  String get importNoBooks => '所选文件中没有任何圣经书卷。';

  @override
  String get importInvalidAbbreviation => '请输入有效的缩写。';

  @override
  String get importSqliteNoBooks => '所选的 SQLite 数据库中没有任何圣经书卷。';

  @override
  String importAbbreviationExists(Object abbreviation) {
    return '已存在缩写为 $abbreviation 的译本。';
  }

  @override
  String get archiveTooLarge => '此 ZIP 文件声明的解压后数据超过了应用允许的大小，已被拒绝。';

  @override
  String get archiveInvalid => '无法打开此 ZIP 文件。该压缩包似乎无效或已损坏。';

  @override
  String get archiveNotText => '无法将此文件解码为圣经文本。';

  @override
  String get archiveUsfmUnsupported => '此 ZIP 包含 USFM 文件，但尚未支持导入 USFM。请改用 USFX ZIP 或 XML 译本。';

  @override
  String get archiveNoXml => '此 ZIP 文件中没有受支持的圣经 XML 文件。';

  @override
  String noDownloadArtifactMessage(Object name) {
    return '$name 没有可用的受支持下载。';
  }

  @override
  String sessionReadUnavailableMessage(Object name) {
    return '暂时无法仅为本次会话打开 $name。请先下载。';
  }

  @override
  String remoteNoBooksMessage(Object name) {
    return '译本 $name 中没有任何圣经书卷。';
  }

  @override
  String downloadedSqliteNoBooksMessage(Object id) {
    return '下载的译本 $id 中没有任何圣经书卷。';
  }

  @override
  String get menuPrayerList => '祷告清单';

  @override
  String get prayerRemoved => '已从祷告清单中移除';

  @override
  String get prayerUndo => '撤销';

  @override
  String get prayerEmptyTitle => '你的祷告清单是空的';

  @override
  String get verseOfDayTitle => '每日经文';

  @override
  String get verseOfDayReadInContext => '在上下文中阅读';

  @override
  String get verseOfDayCopy => '复制经文';

  @override
  String get verseOfDayCopied => '经文已复制';

  @override
  String get verseOfDayLoadError => '无法加载今天的经文，请重试。';

  @override
  String get verseOfDayUnavailable => '今天的经文暂时无法使用。';

  @override
  String get homeGreetingMorning => '早上好';

  @override
  String get homeGreetingAfternoon => '下午好';

  @override
  String get homeGreetingEvening => '晚上好';

  @override
  String get homeContinueReading => '继续阅读';

  @override
  String get verseOfDayShare => '分享经文';

  @override
  String get verseOfDayPreviousDays => '往日经文';

  @override
  String get verseOfDayPreviousDay => '前一天';

  @override
  String get verseOfDayNextDay => '后一天';

  @override
  String get verseOfDayPickDate => '选择日期';

  @override
  String get verseOfDayToday => '今天';

  @override
  String get verseOfDayYesterday => '昨天';

  @override
  String get verseOfDayDayUnavailable => '这一天的经文暂不可用。';

  @override
  String get prayerEmptyMessage => '添加你想在祷告中记念的人、事件和请求。向左滑动某项祷告即可移除。';

  @override
  String prayerTabPraying(int count) {
    return '祷告中 ($count)';
  }

  @override
  String prayerTabAnswered(int count) {
    return '已蒙应允 ($count)';
  }

  @override
  String get prayerAddAction => '添加祷告';

  @override
  String get prayerStartPrayingTitle => '祷告时间';

  @override
  String get prayerStartPraying => '开始';

  @override
  String prayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项祷告',
    );
    return '$_temp0';
  }

  @override
  String prayerAnsweredOn(String date) {
    return '$date蒙应允';
  }

  @override
  String get prayerAnsweredEmptyTitle => '还没有蒙应允的祷告';

  @override
  String get prayerAnsweredEmptyMessage => '当祷告蒙应允时，将其标记为已蒙应允，它会移到这里，记念神的信实。';

  @override
  String get prayerNewTitle => '新祷告';

  @override
  String get prayerEditTitle => '祷告';

  @override
  String get prayerNotFound => '这项祷告已被移除。';

  @override
  String get prayerTitleLabel => '祷告';

  @override
  String get prayerTitleHint => '你在为谁或为什么祷告？';

  @override
  String get prayerDetailsLabel => '详情';

  @override
  String get prayerDetailsHint => '你想记住的内容（可选）';

  @override
  String get prayerVerseAdd => '添加经文';

  @override
  String get prayerVerseRemove => '移除经文';

  @override
  String get prayerVerseShow => '阅读这段经文';

  @override
  String get prayerVerseChange => '更改';

  @override
  String get prayerBackToPrayer => '返回祷告';

  @override
  String get prayerMarkAnswered => '标记为已蒙应允';

  @override
  String get prayerMoveBack => '重新开始为此祷告';

  @override
  String get prayerDelete => '删除祷告';

  @override
  String get prayerAnswerEdit => '编辑应允内容';

  @override
  String get prayerAnswerDialogTitle => '是怎样蒙应允的？';

  @override
  String get prayerAnswerDialogHint => '可选';

  @override
  String get prayerDiscardTitle => '放弃所做的更改？';

  @override
  String get prayerDiscardAction => '放弃';

  @override
  String get prayerKeepEditing => '继续编辑';

  @override
  String prayerProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String get prayerAmen => '阿们';

  @override
  String get prayerNext => '下一个';

  @override
  String get prayerAnsweredAction => '已蒙应允';

  @override
  String get prayerSessionNone => '准备好祷告时再回来吧。';

  @override
  String prayerSessionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你为 $count 项祷告了。',
    );
    return '$_temp0';
  }

  @override
  String get prayerSessionClose => '完成';

  @override
  String get prayerReminderTitle => '每日提醒';

  @override
  String get prayerReminderSubtitle => '每天一条祷告提醒通知';

  @override
  String get prayerReminderTime => '时间';

  @override
  String get prayerReminderDenied => 'From Gravel Hill Bible 的通知已关闭。请在设备设置中允许通知以接收提醒。';

  @override
  String get prayerReminderNotificationTitle => '祷告时间';

  @override
  String get prayerReminderNotificationBody => '花一点时间看看你的祷告清单。';

  @override
  String get prayerSelectionAction => '祷告';

  @override
  String get menuVersesOfTheDay => '每日经文';

  @override
  String get menuHelp => '帮助';

  @override
  String get menuDonate => '捐赠';

  @override
  String get menuGitHubRepository => 'GitHub 仓库';

  @override
  String get comingSoonFeatureFallback => '功能';

  @override
  String comingSoonTitle(Object title) {
    return '$title 尚未开发。';
  }

  @override
  String get comingSoonBody => '此菜单项现在会有意跳转到这里，而不是指向一个不存在的页面。';

  @override
  String get otherPageTitle => '其他页面';

  @override
  String get otherPageBody => '此页面不属于底部标签页';

  @override
  String downloadHttpError(int code) {
    return '服务器返回了错误（HTTP $code）。';
  }

  @override
  String get downloadConnectionFailed => '无法连接。请检查您的网络连接后重试。';

  @override
  String get syncReconnectHint => '点按“立即同步”以重新连接 Google 云端硬盘。';

  @override
  String get privacyPolicyTitle => '隐私政策';

  @override
  String get termsOfServiceTitle => '服务条款';

  @override
  String get webSyncIntroTitle => '保护您的笔记？';

  @override
  String get webSyncIntroWhy => '使用 Google 登录，即可备份您的笔记和高亮，并在所有设备上保持一致。在网页版中这一点尤其重要：笔记保存在此浏览器中，清除浏览数据会将其删除。';

  @override
  String get webSyncIntroPrivacy => '笔记只保存在您自己的 Google 云端硬盘中的私有应用文件夹里。应用无法查看您的其他文件，也没有 From Gravel Hill Bible 服务器。';

  @override
  String get webSyncIntroLater => '您可以随时在“设置 → 同步”中开启。';

  @override
  String get notNowAction => '以后再说';

  @override
  String syncSignedInAs(Object email) {
    return '已登录为 $email。您的笔记将会同步。';
  }

  @override
  String get prayerBackupExport => '导出祷告清单';

  @override
  String get prayerBackupImport => '导入祷告清单';

  @override
  String get prayerBackupHint => '将祷告清单保存为文件，或从文件中添加名字。每行一个名字的文本文件也可以。';

  @override
  String get prayerBackupSubject => '祷告清单';

  @override
  String get prayerBackupExported => '祷告清单已导出。';

  @override
  String get prayerBackupEmpty => '祷告清单为空，没有可导出的内容。';

  @override
  String prayerBackupExportFailed(Object error) {
    return '导出失败：$error';
  }

  @override
  String get prayerBackupInvalid => '此文件不是祷告清单。请使用从本应用导出的文件，或每行一个名字的文本文件。';

  @override
  String prayerBackupImportFailed(Object error) {
    return '导入失败：$error';
  }

  @override
  String prayerBackupImportApplied(int applied, int total) {
    return '已导入 $applied / $total 条。';
  }

  @override
  String prayerBackupImportNothing(int total) {
    return '没有新内容：所有 $total 条都已在你的清单中。';
  }

  @override
  String get addToNoteAction => '添加到笔记';

  @override
  String get addToNoteTooltip => '添加到现有笔记';

  @override
  String get addToNoteCardAction => '添加';

  @override
  String get alreadyInNoteLabel => '已添加';

  @override
  String addedToNoteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 节经文添加到笔记。',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInNoteMessage => '已在此笔记中。';

  @override
  String get addToNoteEmptyMessage => '还没有笔记。请使用“笔记”新建一条。';

  @override
  String get addToNoteFailed => '无法添加到笔记，请重试。';

  @override
  String get menuMemoryGame => '背经游戏';

  @override
  String get syncTypeMemoryVerses => '背诵经文';

  @override
  String get syncTypeMemoryVersesSubtitle => '正在背诵的经文，以及标签、进度和连续天数';

  @override
  String get deleteDataMemoryVersesHint => '包括游戏进度和连续天数';

  @override
  String get memorizeAction => '背诵';

  @override
  String memoryVerseLimit(int count) {
    return '一段背诵经文最多 $count 节';
  }

  @override
  String get memoryOneBookOnly => '请选择同一卷书中的经文来背诵';

  @override
  String get memoryAddTitle => '添加背诵经文';

  @override
  String get memoryChoosePassage => '选择经文';

  @override
  String get memoryThroughVerse => '到第几节';

  @override
  String get memoryWhichVerses => '哪些经文？';

  @override
  String get memoryTagsLabel => '标签';

  @override
  String get memoryTagsHint => '添加标签，例如“安慰”或“诗篇”';

  @override
  String get memoryTextUnavailable => '本设备上的圣经中没有这段经文。';

  @override
  String get memoryAddedMessage => '已添加到背经游戏';

  @override
  String get memoryAlreadySavedMessage => '已在背经游戏中';

  @override
  String get memoryOpenAction => '打开';

  @override
  String get memoryEmptyTitle => '还没有背诵经文';

  @override
  String get memoryEmptyMessage => '在圣经中选择经文并点按“背诵”，或在此添加。';

  @override
  String get memoryAddVerseAction => '添加经文';

  @override
  String get memoryPlayAction => '开始';

  @override
  String get memoryAllTags => '全部';

  @override
  String memoryDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 段经文需要复习',
      zero: '没有需要复习的经文',
    );
    return '$_temp0';
  }

  @override
  String memoryNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 段新经文',
    );
    return '$_temp0';
  }

  @override
  String memoryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续 $count 天',
    );
    return '$_temp0';
  }

  @override
  String memoryXpToday(int xp, int goal) {
    return '今天 $xp / $goal XP';
  }

  @override
  String memoryMasteredCount(int count) {
    return '已背熟 $count';
  }

  @override
  String get memoryModeMixed => '混合';

  @override
  String get memoryModeFillBlanks => '填空';

  @override
  String get memoryModeWordOrder => '排序';

  @override
  String get memoryModeTypeIt => '输入';

  @override
  String get memoryStatusNew => '新';

  @override
  String get memoryStatusDue => '今天复习';

  @override
  String memoryStatusDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后复习',
      one: '明天复习',
    );
    return '$_temp0';
  }

  @override
  String memoryLevelSemantics(int level, int max) {
    return '第 $level 级，共 $max 级';
  }

  @override
  String get memoryRemovedMessage => '已删除背诵经文';

  @override
  String get memorySettingsTitle => '游戏设置';

  @override
  String get memoryDailyGoalLabel => '每日目标';

  @override
  String memoryXpAmount(int xp) {
    return '$xp XP';
  }

  @override
  String get memoryHeartsLabel => '红心';

  @override
  String get memoryHeartsSubtitle => '每次答错扣一颗红心，红心用完游戏结束';

  @override
  String get memoryNoVersesForTags => '没有带这些标签的背诵经文';

  @override
  String get memoryPractiseVerseAction => '练习这段经文';

  @override
  String memoryPlayedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已练习 $count 次',
      zero: '尚未练习',
    );
    return '$_temp0';
  }

  @override
  String get memoryLearnTitle => '先读一遍';

  @override
  String get memoryLearnHint => '大声读一遍，然后继续。';

  @override
  String get memoryFillTitle => '填空';

  @override
  String get memoryOrderTitle => '按顺序排列';

  @override
  String get memoryTypeTitle => '输入每个词的首字母';

  @override
  String memoryPartOf(int index, int count) {
    return '第 $index 部分，共 $count 部分';
  }

  @override
  String get memoryContinue => '继续';

  @override
  String get memoryPerfect => '完美！';

  @override
  String get memoryWellDone => '做得好';

  @override
  String memoryMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '错 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get memoryOutOfHeartsTitle => '红心用完了';

  @override
  String get memoryOutOfHeartsMessage => '再读一遍经文，然后重试。';

  @override
  String get memoryTryAgain => '再试一次';

  @override
  String get memoryDone => '完成';

  @override
  String get memorySessionCompleteTitle => '完成本轮！';

  @override
  String memoryXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String memoryAccuracy(int percent) {
    return '正确率 $percent%';
  }

  @override
  String memoryLeveledUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 段经文升级',
    );
    return '$_temp0';
  }

  @override
  String get memoryGoalReached => '已达成每日目标！';

  @override
  String get memoryQuitTitle => '退出本轮游戏？';

  @override
  String get memoryQuitMessage => '已获得的 XP 会保留。';

  @override
  String get memoryQuitAction => '退出';

  @override
  String get memoryKeepPlaying => '继续玩';

  @override
  String memoryHeartsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 颗红心',
    );
    return '$_temp0';
  }

  @override
  String get memoryTypeFieldLabel => '下一个词的首字母';

  @override
  String get memoryBlank => '空白';

  @override
  String get memoryCorrect => '正确';

  @override
  String get memoryNotQuite => '不太对';

  @override
  String get memoryNothingToPlay => '这里还没有可以练习的经文。';

  @override
  String get memoryUndo => '撤销';
}
