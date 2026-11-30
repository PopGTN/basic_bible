import 'package:basic_bible/src/features/settings/application/view_models/reader_font_view_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Applies the user's chosen reader font to the Bible text only (not the bar
/// or overlays). Overriding the text theme covers styles derived from
/// `Theme.of(context).textTheme`; the DefaultTextStyle merge covers bare
/// `Text` widgets. A null family leaves everything untouched.
///
/// Its own widget, watching only the family, so font-picker state changes
/// (busy/error) never rebuild the reader, and a font change rebuilds only the
/// text that depends on the theme.
///
/// Only the Bible text should get the reader font (#100):
/// - Sheets and dialogs copy the theme and default text style of the context
///   that opens them, so open them with [outside].
/// - Interface text drawn inside the scope, such as tooltips, should use
///   [appTheme].
class ReaderFontScope extends ConsumerWidget {
  const ReaderFontScope({super.key, required this.child});

  final Widget child;

  /// The context just above the nearest reader font scope, where text still
  /// uses the app font. Returns [context] itself when there is no scope above.
  static BuildContext outside(BuildContext context) {
    var result = context;
    context.visitAncestorElements((element) {
      if (element.widget is! ReaderFontScope) return true;
      result = element;
      return false;
    });
    return result;
  }

  /// The app's theme without the reader font, for interface text inside the
  /// scope. The same as `Theme.of(context)` when there is no scope above.
  static ThemeData appTheme(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AppTheme>()?.data ??
      Theme.of(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = ref.watch(readerFontFamilyProvider);
    if (family == null) return child;
    final theme = Theme.of(context);
    return _AppTheme(
      data: theme,
      child: Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamily: family),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(fontFamily: family),
          child: child,
        ),
      ),
    );
  }
}

class _AppTheme extends InheritedWidget {
  const _AppTheme({required this.data, required super.child});

  final ThemeData data;

  @override
  bool updateShouldNotify(_AppTheme oldWidget) => data != oldWidget.data;
}
