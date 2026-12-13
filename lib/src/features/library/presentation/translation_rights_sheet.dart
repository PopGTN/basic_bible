import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/widgets/rights_sheet_parts.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows a translation's copyright, license and source in a bottom sheet.
Future<void> showTranslationRightsSheet(
  BuildContext context,
  BibleTranslation translation,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => TranslationRightsSheet(translation: translation),
  );
}

class TranslationRightsSheet extends StatelessWidget {
  const TranslationRightsSheet({super.key, required this.translation});

  final BibleTranslation translation;

  static Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {
      // No browser available; nothing useful to do.
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final rights = translation.rights;

    final description = translation.description.trim();
    final license = rights == null
        ? ''
        : rights.license.isNotEmpty
        ? rights.license
        : rights.isPublicDomain
        ? t.translationRightsPublicDomain
        : '';

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Text(translation.name, style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${translation.id.toUpperCase()} · '
              '${translation.languageLabel(Localizations.localeOf(context).languageCode)}',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(description, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: 8),
            if (rights == null)
              RightsSheetSection(
                label: t.translationRightsLicenseLabel,
                child: Text(
                  translation.sourceType == BibleSourceType.import
                      ? t.translationRightsUnknownImported
                      : t.translationRightsUnknown,
                ),
              )
            else ...[
              if (license.isNotEmpty)
                RightsSheetSection(
                  label: t.translationRightsLicenseLabel,
                  child: Text(license, style: textTheme.titleMedium),
                ),
              if (rights.copyrightNotice.isNotEmpty)
                RightsSheetSection(
                  label: t.translationRightsNoticeLabel,
                  child: SelectableText(rights.copyrightNotice),
                ),
              if (!rights.allowDownload)
                RightsSheetSection(
                  label: t.translationRightsPermissionsLabel,
                  child: Text(t.translationRightsDownloadNotPermitted),
                ),
              const SizedBox(height: 8),
              if (rights.licenseUrl case final url?)
                RightsLinkTile(
                  icon: Icons.gavel_outlined,
                  label: t.translationRightsViewLicense,
                  url: url,
                  onOpen: _open,
                ),
              if (rights.sourceUrl case final url?)
                RightsLinkTile(
                  icon: Icons.public,
                  label: t.translationRightsSourceLabel,
                  url: url,
                  onOpen: _open,
                ),
              if (rights.notesUrl case final url?)
                RightsLinkTile(
                  icon: Icons.description_outlined,
                  label: t.translationRightsNotesAction,
                  url: url,
                  onOpen: _open,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
