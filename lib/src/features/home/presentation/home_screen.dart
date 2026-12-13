import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_preferences_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_display_preferences_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_font_view_models.dart';
import 'package:basic_bible/src/features/settings/presentation/reader_font_screen.dart';
import 'package:basic_bible/src/features/home/application/view_models/home_navigation_view_model.dart';
import 'package:basic_bible/src/features/hymns/presentation/hymns_tab.dart';
import 'package:basic_bible/src/features/menu/presentation/menu_tab.dart';
import 'package:basic_bible/src/features/reader/application/view_models/split_view_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/split_view/split_reader_layout.dart';
import 'package:basic_bible/src/features/reader/presentation/search/bible_search_screen.dart';
import 'package:basic_bible/src/features/reader/presentation/translation_chip.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_preferences_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/features/settings/application/view_models/theme_view_model.dart';
import 'package:basic_bible/src/features/sync/presentation/web_sync_intro.dart';
import 'package:basic_bible/src/features/sync/presentation/reading_position_offer.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/font_size_service.dart';
import 'package:basic_bible/src/services/line_spacing_service.dart';
import 'package:basic_bible/src/widgets/collapsing_bottom_bar_inset.dart';
import 'package:basic_bible/src/widgets/horizontal_mouse_scroll_list.dart';
import 'package:basic_bible/src/widgets/theme_preview_card.dart';

import 'home_tab.dart';

class _HomeTabDefinition {
  const _HomeTabDefinition({
    required this.widget,
    required this.title,
    required this.icon,
    this.titleWidget,
    this.actions,
  });

  final Widget widget;
  final String title;
  final IconData icon;

  /// Replaces the plain [title] text in the app bar (e.g. the Hymns tab's
  /// book switcher).
  final Widget? titleWidget;
  final List<Widget>? actions;
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late int _currentIndex; // currently selected tab index

  // Animation controllers for BottomNav + AppBar show/hide
  late final AnimationController _bottomNavController;
  late final AnimationController _appBarController;

  // Tracks the previous isWide value so we can reset controllers when the
  // layout transitions from wide → small. Without this, a scroll-induced
  // reverse() on a wide screen leaves the controllers at 0 and the bottom nav
  // stays invisible after the user resizes back to a small window.
  bool _wasWide = false;

  // Stable key so BibleViewerTab's State (and its loaded Bible data) is
  // preserved when the body restructures between wide (Row) and small layouts.
  // Without this Flutter disposes and recreates the state on every breakpoint
  // crossing, causing a full reload spinner each time.
  final _bibleViewerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _currentIndex = ref.read(homeTabIndexProvider);
    _bottomNavController = _createController();
    _appBarController = _createController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Warm the current translation metadata from the shell provider so
      // navigation and chapter pickers are ready without hydrating all verses.
      ref.read(bibleBooksShellProvider.notifier).preloadCurrentTranslation();
      maybeOfferWebSync(context, ref);
    });
  }

  // Factory method for creating consistent controllers
  AnimationController _createController() => AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
    value: 1.0, // start fully visible
  );

  @override
  void dispose() {
    _bottomNavController.dispose();
    _appBarController.dispose();
    super.dispose();
  }

  // === Animation helpers for child widgets (BibleViewerTab) ===
  // Safe to call repeatedly (readers call these on every scroll step, and in
  // split view two readers share the bars): only starts an animation when the
  // bar isn't already heading that way.
  void showBottomNav() => _show(_bottomNavController);

  void hideBottomNav() => _hide(_bottomNavController);

  void showAppBar() => _show(_appBarController);

  void hideAppBar() => _hide(_appBarController);

  static void _show(AnimationController bar) {
    if (!bar.isForwardOrCompleted) bar.forward();
  }

  static void _hide(AnimationController bar) {
    if (bar.isForwardOrCompleted) bar.reverse();
  }

  Future<void> _anchorVisibleContinuousReferenceIfNeeded(WidgetRef ref) async {
    if (!ref.read(continuousScrollingProvider)) return;

    final visibleReference = ref.read(visibleReaderReferenceProvider);
    if (visibleReference == null) return;

    final currentReference = ref.read(currentReferenceProvider);
    await ref
        .read(currentReferenceProvider.notifier)
        .setReference(
          BibleReference(
            bookId: visibleReference.bookId,
            chapter: visibleReference.chapter,
            verse: currentReference.verse,
          ),
          // Re-anchoring only: don't re-emphasise the old verse (#22).
          focusVerse: false,
        );
  }

  void _showBibleViewerSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // No explicit backgroundColor: a value read from Theme.of(context) here
      // is captured once when the sheet opens, so switching theme from inside
      // this very sheet left its background on the old theme (#83). Letting
      // the sheet resolve its colour from the live theme keeps it in sync and
      // matches every other bottom sheet in the app.
      // A light scrim keeps the Bible text readable behind the sheet so size
      // and spacing changes can be judged live.
      barrierColor: Colors.black12,
      builder: (sheetContext) {
        // Opens at half height with the text controls on top, leaving the
        // reader visible; drag up for the remaining settings.
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.25,
          maxChildSize: 0.92,
          snap: true,
          snapSizes: const [0.5, 0.92],
          shouldCloseOnMinExtent: true,
          builder: (context, scrollController) => Consumer(
            builder: (context, ref, child) {
              final themeMode = ref.watch(themeProvider);
              final layoutMode = ref.watch(readerLayoutModeProvider);

              return _BibleViewerSettingsSheet(
                scrollController: scrollController,
                themeMode: themeMode,
                layoutMode: layoutMode,
                continuousScrolling: ref.watch(continuousScrollingProvider),
                showNotesAcrossTranslations: ref.watch(
                  showNotesAcrossTranslationsProvider,
                ),
                highlightStrongsWords: ref.watch(underlineWordMetadataProvider),
                onDecreaseFont: () => _stepFontSize(-2),
                onIncreaseFont: () => _stepFontSize(2),
                onLineSpacingSelected: LineSpacingService.instance.setSpacing,
                onThemeSelected: (mode) {
                  ref.read(themeProvider.notifier).setTheme(mode);
                },
                onLayoutSelected: (mode) async {
                  await _anchorVisibleContinuousReferenceIfNeeded(ref);
                  ref
                      .read(readerLayoutModeProvider.notifier)
                      .setLayoutMode(mode);
                },
                onContinuousScrollingChanged: (value) {
                  if (!value) {
                    _anchorVisibleContinuousReferenceIfNeeded(ref);
                  }
                  ref
                      .read(continuousScrollingProvider.notifier)
                      .setEnabled(value);
                },
                onShowNotesAcrossTranslationsChanged: (value) {
                  ref
                      .read(showNotesAcrossTranslationsProvider.notifier)
                      .setEnabled(value);
                },
                onHighlightStrongsWordsChanged: (value) {
                  ref
                      .read(underlineWordMetadataProvider.notifier)
                      .setEnabled(value);
                },
                fontName: readerFontDisplayName(
                  ref.watch(
                    readerFontProvider.select((state) => state.selected),
                  ),
                  AppLocalizations.of(context)!,
                ),
                onOpenFontSettings: () {
                  Navigator.of(sheetContext).pop();
                  context.push('/home/font');
                },
                onOpenAllSettings: () {
                  Navigator.of(sheetContext).pop();
                  context.go('/home/settings');
                },
              );
            },
          ),
        );
      },
    );
  }

  void _stepFontSize(double delta) {
    final service = FontSizeService.instance;
    service.setSize(
      (service.size + delta).clamp(
        FontSizeService.minSize,
        FontSizeService.maxSize,
      ),
    );
  }

  void _handleBibleViewerMenuAction(
    BuildContext context,
    WidgetRef ref,
    _BibleViewerMenuAction action,
  ) {
    switch (action) {
      case _BibleViewerMenuAction.relatedContent:
        context.go('/coming-soon/related-content');
      case _BibleViewerMenuAction.fontsAndSettings:
        _showBibleViewerSettings(context, ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    listenForReadingPositionOffers(context, ref);
    final syncedTabIndex = ref.watch(homeTabIndexProvider);
    if (syncedTabIndex != _currentIndex) {
      _currentIndex = syncedTabIndex;
    }

    // Responsive checks
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1100; // large screen breakpoint
    final isSmall = !isWide;

    // When the layout transitions from wide → small, the scroll handler may
    // have left the controllers at 0 (hidden) while the bottom nav was not
    // rendered. Reset them so the bar is visible on the first small-screen
    // frame — scroll-hide will take over naturally from there.
    if (_wasWide && !isWide) {
      _bottomNavController.value = 1.0;
      _appBarController.value = 1.0;
    }
    _wasWide = isWide;

    // Adjust animation duration for small vs wide
    final duration = isSmall
        ? const Duration(milliseconds: 250)
        : Duration.zero;
    _bottomNavController.duration = duration;
    _appBarController.duration = duration;

    final tabs = _buildTabs(t, isSmall);
    final currentTab = tabs[_currentIndex];
    final isBibleTab = _currentIndex == HomeTabs.bible;

    return Scaffold(
      // Top bar changes depending on device size + tab
      appBar: _buildAppBar(currentTab, isWide, isBibleTab),

      // Main content
      body: isWide
          ? Row(
              children: [
                // Side navigation for wide screens
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (i) => setState(() {
                    _currentIndex = i;
                    ref.read(homeTabIndexProvider.notifier).state = i;
                  }),
                  labelType: NavigationRailLabelType.all,
                  destinations: tabs
                      .map(
                        (tab) => NavigationRailDestination(
                          icon: Icon(tab.icon),
                          label: Text(tab.title),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: currentTab.widget),
              ],
            )
          : CollapsingBottomBarInset(
              barVisibility: _bottomNavController,
              child: currentTab.widget,
            ),

      // Bottom navigation only for small screens
      bottomNavigationBar: isWide
          ? null
          : SizeTransition(
              sizeFactor: _bottomNavController.drive(
                CurveTween(curve: Curves.easeInOut),
              ),
              axisAlignment: -1,
              child: Theme(
                // The bottom tabs should switch immediately without the
                // default Material ripple since this shell is being styled
                // more like a static app dock than a tappable card row.
                data: Theme.of(context).copyWith(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                ),
                child: BottomNavigationBar(
                  // Must stay fixed: with 4+ items Flutter defaults to the
                  // "shifting" style, which ignores the theme's background
                  // and draws the bar transparent (it vanished on phones
                  // when the Hymns tab became the 4th item).
                  type: BottomNavigationBarType.fixed,
                  currentIndex: _currentIndex,
                  onTap: (i) => setState(() {
                    _currentIndex = i;
                    ref.read(homeTabIndexProvider.notifier).state = i;
                  }),
                  items: tabs
                      .map(
                        (tab) => BottomNavigationBarItem(
                          icon: Icon(tab.icon),
                          label: tab.title,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
    );
  }

  List<_HomeTabDefinition> _buildTabs(AppLocalizations t, bool isSmall) {
    // Both split-view panes are the same reader (#84).
    BibleViewerTab reader({Key? key}) => BibleViewerTab(
      key: key,
      showBottomNav: showBottomNav,
      hideBottomNav: hideBottomNav,
      showAppBar: showAppBar,
      hideAppBar: hideAppBar,
      isSmallDevice: isSmall,
    );
    return [
      _HomeTabDefinition(
        widget: const HomeTab(),
        title: t.home,
        icon: Icons.home,
      ),
      _HomeTabDefinition(
        widget: SplitReaderLayout(
          primary: reader(key: _bibleViewerKey),
          secondary: reader(),
        ),
        title: t.bible,
        icon: Icons.menu_book,
      ),
      _HomeTabDefinition(
        widget: const HymnsTab(),
        title: t.hymnsTab,
        icon: Icons.library_music,
        titleWidget: const HymnalTitleButton(),
        actions: hymnsTabActions(context),
      ),
      _HomeTabDefinition(
        widget: const MenuTab(),
        title: t.menu,
        icon: Icons.menu,
      ),
    ];
  }

  /// The reader toolbar. In split view (#84) it starts with the second
  /// pane's translation chip, left of the tools as in YouVersion.
  List<Widget> _readerActions() => [
    const SplitPaneTranslationChip(),
    Consumer(
      builder: (context, ref, _) {
        // Hidden where split view isn't offered (a phone held upright).
        if (!SplitReaderLayout.isAvailable(context)) {
          return const SizedBox.shrink();
        }
        final split = ref.watch(splitViewEnabledProvider);
        return IconButton(
          isSelected: split,
          icon: const Icon(Icons.vertical_split_outlined),
          selectedIcon: const Icon(Icons.vertical_split),
          tooltip: split
              ? AppLocalizations.of(context)!.closeSplitViewTooltip
              : AppLocalizations.of(context)!.splitViewTooltip,
          onPressed: () => ref.read(splitViewEnabledProvider.notifier).toggle(),
        );
      },
    ),
    // Audio settings: will open a sheet for playback speed, audio track,
    // etc. Hidden until audio playback exists (the play button itself is in
    // the chapter bar, also commented out).
    // IconButton(
    //   icon: const Icon(Icons.volume_up),
    //   onPressed: () => _showAudioSettingsSheet(context),
    //   tooltip: AppLocalizations.of(context)!.audioOptionsTooltip,
    // ),
    IconButton(
      icon: const Icon(Icons.search),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const BibleSearchScreen()),
      ),
      tooltip: AppLocalizations.of(context)!.searchTooltip,
    ),
    Consumer(
      builder: (context, ref, child) {
        final colors = Theme.of(context).colorScheme;
        return PopupMenuButton<_BibleViewerMenuAction>(
          color: colors.surfaceContainerHigh,
          tooltip: AppLocalizations.of(context)!.readerOptionsTooltip,
          style: IconButton.styleFrom(
            backgroundColor: colors.surfaceContainerHighest,
            foregroundColor: colors.onSurface,
            minimumSize: const Size(40, 40),
            padding: const EdgeInsets.all(8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colors.outlineVariant),
            ),
          ),
          onSelected: (action) =>
              _handleBibleViewerMenuAction(context, ref, action),
          itemBuilder: (context) => [
            if (_showRelatedContent)
              PopupMenuItem(
                value: _BibleViewerMenuAction.relatedContent,
                child: Row(
                  children: [
                    Icon(Icons.library_books_outlined, color: colors.onSurface),
                    const SizedBox(width: 12),
                    Text(
                      AppLocalizations.of(context)!.relatedContentAction,
                      style: TextStyle(color: colors.onSurface),
                    ),
                  ],
                ),
              ),
            PopupMenuItem(
              value: _BibleViewerMenuAction.fontsAndSettings,
              child: Row(
                children: [
                  Icon(Icons.text_fields, color: colors.onSurface),
                  const SizedBox(width: 12),
                  Text(
                    AppLocalizations.of(context)!.fontsAndSettingsAction,
                    style: TextStyle(color: colors.onSurface),
                  ),
                ],
              ),
            ),
          ],
          // The overflow trigger needs its own surface so it remains
          // legible on darker reader app bars instead of reading like
          // a low-contrast floating glyph.
          icon: Icon(Icons.more_horiz, color: colors.onSurface),
        );
      },
    ),
    // Translation entry point for the dedicated Versions screen.
    TranslationChip(onPressed: () => context.push('/home/translations')),
  ];

  /// Builds the AppBar depending on screen size & active tab
  PreferredSizeWidget _buildAppBar(
    _HomeTabDefinition tab,
    bool isWide,
    bool isBible,
  ) {
    final title = tab.titleWidget ?? Text(tab.title);

    // The Bible tab's reader tools, or the tab's own actions.
    final actions = isBible ? _readerActions() : tab.actions;
    // Split view side by side: the second pane's chip, lined up with the
    // divider instead of in the actions row (#84).
    final flexibleSpace = isBible
        ? const SplitPaneTranslationChip(alignToDivider: true)
        : null;

    final barColors = HomeAppBarColors.of(Theme.of(context));

    // === Wide screen → static AppBar ===
    if (isWide) {
      return AppBar(
        title: title,
        backgroundColor: barColors.background,
        foregroundColor: barColors.foreground,
        flexibleSpace: flexibleSpace,
        actions: actions,
      );
    }

    // === Small screen → animated AppBar (show/hide on scroll) ===
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: SizeTransition(
        sizeFactor: _appBarController.drive(
          CurveTween(curve: Curves.easeInOut),
        ),
        axisAlignment: -1,
        child: AppBar(
          title: title,
          backgroundColor: barColors.background,
          foregroundColor: barColors.foreground,
          flexibleSpace: flexibleSpace,
          actions: actions,
        ),
      ),
    );
  }
}

enum _BibleViewerMenuAction { relatedContent, fontsAndSettings }

/// "Related Content" in the reader's menu only opens a coming-soon page, so
/// it is hidden until the feature exists. Set to true to show it again.
const bool _showRelatedContent = false;

class _BibleViewerSettingsSheet extends StatelessWidget {
  const _BibleViewerSettingsSheet({
    required this.scrollController,
    required this.themeMode,
    required this.layoutMode,
    required this.continuousScrolling,
    required this.showNotesAcrossTranslations,
    required this.highlightStrongsWords,
    required this.onDecreaseFont,
    required this.onIncreaseFont,
    required this.onLineSpacingSelected,
    required this.onThemeSelected,
    required this.onLayoutSelected,
    required this.onContinuousScrollingChanged,
    required this.onShowNotesAcrossTranslationsChanged,
    required this.onHighlightStrongsWordsChanged,
    required this.fontName,
    required this.onOpenFontSettings,
    required this.onOpenAllSettings,
  });

  final ScrollController scrollController;
  final AppThemeMode themeMode;
  final ReaderLayoutMode layoutMode;
  final bool continuousScrolling;
  final bool showNotesAcrossTranslations;

  /// "Highlight Strong's Words", also in Settings: tagged words are
  /// underlined and coloured, showing which can be looked up.
  final bool highlightStrongsWords;
  final VoidCallback onDecreaseFont;
  final VoidCallback onIncreaseFont;
  final ValueChanged<LineSpacing> onLineSpacingSelected;
  final ValueChanged<AppThemeMode> onThemeSelected;
  final ValueChanged<ReaderLayoutMode> onLayoutSelected;
  final ValueChanged<bool> onContinuousScrollingChanged;
  final ValueChanged<bool> onShowNotesAcrossTranslationsChanged;
  final ValueChanged<bool> onHighlightStrongsWordsChanged;
  final String fontName;
  final VoidCallback onOpenFontSettings;
  final VoidCallback onOpenAllSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([
                FontSizeService.instance.notifier,
                LineSpacingService.instance.notifier,
              ]),
              builder: (context, child) {
                final size = FontSizeService.instance.size;
                final spacing = LineSpacingService.instance.spacing;
                return Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FontAdjustButton(
                          label: 'A',
                          fontSize: 18,
                          semanticLabel: l10n.readerDecreaseTextSize,
                          onPressed: size > FontSizeService.minSize
                              ? onDecreaseFont
                              : null,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 54,
                        color: colors.outlineVariant.withValues(alpha: 0.5),
                      ),
                      Expanded(
                        child: _FontAdjustButton(
                          label: 'A',
                          fontSize: 32,
                          semanticLabel: l10n.readerIncreaseTextSize,
                          onPressed: size < FontSizeService.maxSize
                              ? onIncreaseFont
                              : null,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 54,
                        color: colors.outlineVariant.withValues(alpha: 0.5),
                      ),
                      _LineSpacingButton(
                        spacing: spacing,
                        title: l10n.readerLineSpacingTitle,
                        valueLabel: _lineSpacingLabel(l10n, spacing),
                        onPressed: () => onLineSpacingSelected(
                          LineSpacing.values[(spacing.index + 1) %
                              LineSpacing.values.length],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                border: Border.all(color: colors.outlineVariant),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _SettingsRow(
                    title: AppLocalizations.of(context)!.readerFontTitle,
                    value: fontName,
                    icon: Icons.chevron_right,
                    onTap: onOpenFontSettings,
                  ),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.7),
                  ),
                  _ToggleSettingsRow(
                    title: AppLocalizations.of(
                      context,
                    )!.continuousScrollingTitle,
                    value: continuousScrolling,
                    onChanged: onContinuousScrollingChanged,
                  ),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.7),
                  ),
                  _ToggleSettingsRow(
                    title: AppLocalizations.of(context)!.documentModeTitle,
                    value: layoutMode == ReaderLayoutMode.document,
                    onChanged: (value) {
                      onLayoutSelected(
                        value
                            ? ReaderLayoutMode.document
                            : ReaderLayoutMode.verseList,
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.7),
                  ),
                  _ToggleSettingsRow(
                    title: AppLocalizations.of(
                      context,
                    )!.showNotesAcrossTranslationsTitle,
                    value: showNotesAcrossTranslations,
                    onChanged: onShowNotesAcrossTranslationsChanged,
                  ),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.7),
                  ),
                  _ToggleSettingsRow(
                    title: l10n.settingsHighlightStrongsTitle,
                    value: highlightStrongsWords,
                    onChanged: onHighlightStrongsWordsChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              AppLocalizations.of(context)!.theme,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 146,
              child: HorizontalMouseScrollList(
                children: [
                  for (final mode in AppThemeMode.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ThemePreviewCard(
                        mode: mode,
                        selected: mode == themeMode,
                        onTap: () => onThemeSelected(mode),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: onOpenAllSettings,
                icon: const Icon(Icons.settings),
                label: Text(AppLocalizations.of(context)!.allSettingsAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _lineSpacingLabel(AppLocalizations l10n, LineSpacing spacing) {
  return switch (spacing) {
    LineSpacing.compact => l10n.readerLineSpacingCompact,
    LineSpacing.normal => l10n.readerLineSpacingNormal,
    LineSpacing.relaxed => l10n.readerLineSpacingRelaxed,
    LineSpacing.loose => l10n.readerLineSpacingLoose,
  };
}

/// Cycles the reader line spacing. The icon is a few "text lines" whose gaps
/// match the current spacing, so each tap shows the change at a glance.
class _LineSpacingButton extends StatelessWidget {
  const _LineSpacingButton({
    required this.spacing,
    required this.title,
    required this.valueLabel,
    required this.onPressed,
  });

  final LineSpacing spacing;
  final String title;
  final String valueLabel;
  final VoidCallback onPressed;

  /// Gap between the icon's lines for each preset, in logical pixels.
  static double _gapFor(LineSpacing spacing) => switch (spacing) {
    LineSpacing.compact => 2.5,
    LineSpacing.normal => 4.5,
    LineSpacing.relaxed => 6.5,
    LineSpacing.loose => 8.5,
  };

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Tooltip(
      message: '$title: $valueLabel',
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: title,
        value: valueLabel,
        onTap: onPressed,
        excludeSemantics: true,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            width: 76,
            height: 56,
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _gapFor(spacing)),
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                builder: (context, gap, _) => CustomPaint(
                  size: const Size(26, 34),
                  painter: _SpacingLinesPainter(gap: gap, color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Four rounded lines, vertically centred, [gap] apart; the last one is
/// shorter, like the end of a paragraph.
class _SpacingLinesPainter extends CustomPainter {
  const _SpacingLinesPainter({required this.gap, required this.color});

  final double gap;
  final Color color;

  static const _lineCount = 4;
  static const _stroke = 2.4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    const half = _stroke / 2;
    final blockHeight = (_lineCount - 1) * (gap + _stroke);
    var y = (size.height - blockHeight) / 2;
    for (var i = 0; i < _lineCount; i++) {
      final end = i == _lineCount - 1 ? size.width * 0.6 : size.width;
      canvas.drawLine(Offset(half, y), Offset(end - half, y), paint);
      y += gap + _stroke;
    }
  }

  @override
  bool shouldRepaint(_SpacingLinesPainter old) =>
      old.gap != gap || old.color != color;
}

class _FontAdjustButton extends StatelessWidget {
  const _FontAdjustButton({
    required this.label,
    required this.fontSize,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String label;
  final double fontSize;
  final String semanticLabel;

  /// Null disables the button (size already at its limit).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = onPressed == null
        ? colors.onSurface.withValues(alpha: 0.38)
        : colors.onSurface;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: fontSize, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(value, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
            Icon(icon, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _ToggleSettingsRow extends StatelessWidget {
  const _ToggleSettingsRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
