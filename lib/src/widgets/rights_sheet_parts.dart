import 'package:flutter/material.dart';

/// A labelled part of a rights or sources sheet (a translation's rights, the
/// Strong's dictionary sources): the label in the primary colour, then its
/// content.
class RightsSheetSection extends StatelessWidget {
  const RightsSheetSection({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

/// A link of a rights or sources sheet: what it opens, the site it is on,
/// and an open-in-browser icon.
class RightsLinkTile extends StatelessWidget {
  const RightsLinkTile({
    super.key,
    required this.icon,
    required this.label,
    required this.url,
    required this.onOpen,
  });

  final IconData icon;
  final String label;
  final String url;
  final Future<void> Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        Uri.tryParse(url)?.host ?? url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => onOpen(url),
    );
  }
}
