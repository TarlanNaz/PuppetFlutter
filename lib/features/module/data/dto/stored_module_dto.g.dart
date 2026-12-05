// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_module_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredModuleDto _$StoredModuleDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoredModuleDto', json, ($checkedConvert) {
      final val = StoredModuleDto(
        slug: $checkedConvert('slug', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        downloads: $checkedConvert('downloads', (v) => (v as num).toInt()),
        ownerUsername: $checkedConvert('ownerUsername', (v) => v as String),
        version: $checkedConvert('version', (v) => v as String),
        summary: $checkedConvert('summary', (v) => v as String),
        license: $checkedConvert('license', (v) => v as String),
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        updatedAt: $checkedConvert(
          'updatedAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StoredModuleDtoToJson(StoredModuleDto instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'name': instance.name,
      'downloads': instance.downloads,
      'ownerUsername': instance.ownerUsername,
      'version': instance.version,
      'summary': instance.summary,
      'license': instance.license,
      'tags': instance.tags,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
