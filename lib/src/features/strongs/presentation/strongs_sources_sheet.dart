import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';
import 'package:basic_bible/src/widgets/app_about.dart';
import 'package:basic_bible/src/widgets/external_link.dart';
import 'package:basic_bible/src/widgets/rights_sheet_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String _openScripturesUrl = 'https://github.com/openscriptures/strongs';
const String _stepBibleUrl = 'https://STEPBible.github.io/STEPBible-Data';
const String _ccByUrl = 'https://creativecommons.org/licenses/by/4.0/';
const String _ubsUrl = 'https://github.com/ubsicap/ubs-open-license';
const String _ccBySaUrl = 'https://creativecommons.org/licenses/by-sa/4.0/';

/// The licence name, as the licence itself writes it.
const String _ccByName = 'CC BY 4.0';
const String _ccBySaName = 'CC BY-SA 4.0';

/// Shows where the dictionary's text comes from: the full credit for each
/// source, links to the data and its licence, and the app's open-source
/// licenses (where the list of changes is). The Strong's sheet credits its
/// sources in one tappable line that opens this.
Future<void> showStrongsSourcesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const StrongsSourcesSheet(),
  );
}

/// Laid out like the translation rights sheet, so a dictionary's credits
/// read the same way as a Bible's. The United Bible Societies are credited
/// in the languages whose meanings come from their dictionaries.
class StrongsSourcesSheet extends ConsumerWidget {
  const StrongsSourcesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final usesUbs =
        ref
            .watch(
              strongsMeaningsFileProvider(ref.watch(strongsLanguageProvider)),
            )
            ?.kind ==
        StrongsMeaningsKind.ubs;
    final textTheme = Theme.of(context).textTheme;
    Future<void> open(String url) => openExternalLink(context, url);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Text(t.strongsSourcesTitle, style: textTheme.headlineSmall),
            RightsSheetSection(
              label: t.strongsSourceStrongsLabel,
              child: _Credit(
                license: t.translationRightsPublicDomain,
                text: t.strongsSourceStrongsBody,
              ),
            ),
            RightsLinkTile(
              icon: Icons.public,
              label: t.strongsSourceDataLink,
              url: _openScripturesUrl,
              onOpen: open,
            ),
            RightsSheetSection(
              label: t.strongsSourceStepLabel,
              child: _Credit(license: _ccByName, text: t.strongsSourceStepBody),
            ),
            RightsLinkTile(
              icon: Icons.public,
              label: t.strongsSourceDataLink,
              url: _stepBibleUrl,
              onOpen: open,
            ),
            RightsLinkTile(
              icon: Icons.gavel_outlined,
              label: t.translationRightsViewLicense,
              url: _ccByUrl,
              onOpen: open,
            ),
            if (usesUbs) ...[
              RightsSheetSection(
                label: t.strongsSourceUbsLabel,
                child: _Credit(
                  license: _ccBySaName,
                  text: t.strongsSourceUbsBody,
                ),
              ),
              RightsLinkTile(
                icon: Icons.public,
                label: t.strongsSourceDataLink,
                url: _ubsUrl,
                onOpen: open,
              ),
              RightsLinkTile(
                icon: Icons.gavel_outlined,
                label: t.translationRightsViewLicense,
                url: _ccBySaUrl,
                onOpen: open,
              ),
            ],
            const Divider(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_outlined),
              title: Text(t.openSourceLicensesTitle),
              subtitle: Text(t.strongsSourcesLicensesSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showAppLicenses(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// A source's licence, then who made it.
class _Credit extends StatelessWidget {
  const _Credit({required this.license, required this.text});

  final String license;
  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(license, style: textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(text, style: textTheme.bodyMedium),
      ],
    );
  }
}
