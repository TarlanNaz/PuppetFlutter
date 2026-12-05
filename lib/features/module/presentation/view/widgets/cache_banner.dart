import 'package:flutter/material.dart';
import 'package:puppet/l10n/app_localizations.dart';

class CacheBanner extends StatelessWidget {
  const CacheBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          spacing: 8,
          children: [
            Icon(Icons.cloud_off, color: colors.onSecondaryContainer, size: 20),
            Expanded(
              child: Text(
                AppLocalizations.of(context).cachedData,
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
