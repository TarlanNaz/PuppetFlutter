import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:puppet/common/platform/export_result.dart';
import 'package:puppet/common/widgets/app_scaffold.dart';
import 'package:puppet/features/module/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:puppet/features/module/presentation/view/widgets/module_card.dart';
import 'package:puppet/l10n/app_localizations.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<FavoritesCubit>().state;
    return AppScaffold(
      title: l10n.favoritesTitle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: state.isSaving ? null : () => _export(context),
              icon: const Icon(Icons.download),
              label: Text(l10n.actionExportFavorites),
            ),
          ),
          Expanded(
            child: state.items.isEmpty
                ? Center(child: Text(l10n.noFavorites))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: state.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) => ModuleCard(
                      module: state.items[index],
                      fromFavorites: true,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final result = await context.read<FavoritesCubit>().export();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (result) {
      ExportSaved(:final path) => l10n.exportSaved(path),
      ExportDownloaded() => l10n.exportDownloaded,
      ExportUnsupported() => l10n.exportUnsupported,
      ExportFailed() => l10n.exportFailed,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: SelectableText(message)));
  }
}
