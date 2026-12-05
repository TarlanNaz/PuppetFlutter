import 'package:puppet/features/module/data/dto/stored_module_dto.dart';
import 'package:puppet/features/module/domain/module_model.dart';

extension StoredModuleDtoMapper on StoredModuleDto {
  ModuleModel toModel() => ModuleModel(
    slug: slug,
    name: name,
    downloads: downloads,
    ownerUsername: ownerUsername,
    version: version,
    summary: summary,
    license: license,
    tags: tags,
    updatedAt: updatedAt,
  );
}

extension StoredModuleMapper on ModuleModel {
  StoredModuleDto toStored() => StoredModuleDto(
    slug: slug,
    name: name,
    downloads: downloads,
    ownerUsername: ownerUsername,
    version: version,
    summary: summary,
    license: license,
    tags: tags,
    updatedAt: updatedAt,
  );
}
