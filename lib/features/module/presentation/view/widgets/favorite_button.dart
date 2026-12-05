import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:puppet/features/module/domain/module_model.dart';
import 'package:puppet/features/module/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:puppet/l10n/app_localizations.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.module});

  final ModuleModel module;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FavoritesCubit>().state;
    final selected = state.contains(module.slug);
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: selected ? l10n.actionRemoveFavorite : l10n.actionAddFavorite,
      isSelected: selected,
      icon: const Icon(Icons.star_outline),
      selectedIcon: const Icon(Icons.star),
      onPressed: state.isSaving ? null : () => _toggle(context),
    );
  }

  Future<void> _toggle(BuildContext context) async {
    final saved = await context.read<FavoritesCubit>().toggle(module);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).favoriteSaveFailed),
        ),
      );
    }
  }
}
