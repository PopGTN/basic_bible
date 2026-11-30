import 'package:basic_bible/src/widgets/external_link.dart';
import 'package:flutter/material.dart';

/// Opens one of the public guides (bible-data/docs) in the browser.
Future<void> openHymnGuide(BuildContext context, String url) =>
    openExternalLink(context, url);

/// A help button that opens [url].
class HymnGuideLink extends StatelessWidget {
  const HymnGuideLink({super.key, required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: const Icon(Icons.help_outline),
    label: Text(label),
    onPressed: () => openHymnGuide(context, url),
  );
}
