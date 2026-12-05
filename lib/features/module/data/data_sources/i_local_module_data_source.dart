import 'package:puppet/features/module/data/dto/stored_module_dto.dart';

typedef StoredModulePage = ({List<StoredModuleDto> items, bool hasMore});
typedef StoredModuleDetails = ({
  StoredModuleDto module,
  List<StoredModuleDto> related,
});

abstract interface class ILocalModuleDataSource {
  Future<StoredModulePage?> getPage(String query, int offset, int limit);
  Future<void> savePage(
    String query,
    int offset,
    int limit,
    StoredModulePage page,
  );

  Future<StoredModuleDetails?> getDetails(String slug);
  Future<void> saveDetails(String slug, StoredModuleDetails details);

  Future<List<StoredModuleDto>> getFavorites();
  Future<void> saveFavorites(List<StoredModuleDto> items);
}
