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
/// Sheets and dialogs copy the theme and default text style of the context
/// that opens them, so anything inside this scope must open them with
/// [outside]; otherwise their whole interface takes the reader font (#100).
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = ref.watch(
      readerFontProvider.select((state) => state.selected.family),
    );
    if (family == null) return child;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: family),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(fontFamily: family),
        child: child,
      ),
    );
  }
}
