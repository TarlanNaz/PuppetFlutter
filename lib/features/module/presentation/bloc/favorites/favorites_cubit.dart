import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:puppet/common/platform/export_result.dart';
import 'package:puppet/features/module/data/favorites_repository.dart';
import 'package:puppet/features/module/domain/module_model.dart';

final class FavoritesState {
  FavoritesState(List<ModuleModel> items, {this.isSaving = false})
    : items = List.unmodifiable(items);

  final List<ModuleModel> items;
  final bool isSaving;

  bool contains(String slug) => items.any((item) => item.slug == slug);
}

final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository, List<ModuleModel> initialItems)
    : super(FavoritesState(initialItems));

  final FavoritesRepository _repository;

  Future<bool> toggle(ModuleModel module) async {
    if (state.isSaving) return true;
    final previous = state.items;
    final next = [
      for (final item in previous)
        if (item.slug != module.slug) item,
      if (!state.contains(module.slug)) module,
    ];
    emit(FavoritesState(previous, isSaving: true));
    try {
      await _repository.save(next);
    } catch (_) {
      if (!isClosed) emit(FavoritesState(previous));
      return false;
    }
    if (!isClosed) emit(FavoritesState(next));
    return true;
  }

  Future<ExportResult> export() => _repository.export(state.items);
}
