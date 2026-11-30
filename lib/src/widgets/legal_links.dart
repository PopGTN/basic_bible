import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/widgets/external_link.dart';
import 'package:flutter/material.dart';

/// The public privacy policy and terms (web/privacy/ and web/terms/, published
/// with every web deploy). Stores and Google's sign-in review need them at a
/// public address, so the app links there rather than keeping its own copy.
const kPrivacyPolicyUrl = String.fromEnvironment(
  'PRIVACY_POLICY_URL',
  defaultValue: 'https://bible.joshuamc.ca/privacy/',
);
const kTermsOfServiceUrl = String.fromEnvironment(
  'TERMS_OF_SERVICE_URL',
  defaultValue: 'https://bible.joshuamc.ca/terms/',
);

void openPrivacyPolicy(BuildContext context) =>
    openExternalLink(context, kPrivacyPolicyUrl);

void openTermsOfService(BuildContext context) =>
    openExternalLink(context, kTermsOfServiceUrl);

/// "Privacy policy · Terms of service" as two small buttons.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      children: [
        TextButton(
          onPressed: () => openPrivacyPolicy(context),
          child: Text(t.privacyPolicyTitle),
        ),
        TextButton(
          onPressed: () => openTermsOfService(context),
          child: Text(t.termsOfServiceTitle),
        ),
      ],
    );
  }
}
