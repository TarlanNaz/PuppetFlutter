import 'package:json_annotation/json_annotation.dart';

part 'stored_module_dto.g.dart';

@JsonSerializable(createToJson: true)
final class StoredModuleDto {
  const StoredModuleDto({
    required this.slug,
    required this.name,
    required this.downloads,
    required this.ownerUsername,
    required this.version,
    required this.summary,
    required this.license,
    required this.tags,
    required this.updatedAt,
  });

  factory StoredModuleDto.fromJson(Map<String, dynamic> json) =>
      _$StoredModuleDtoFromJson(json);

  final String slug;
  final String name;
  final int downloads;
  final String ownerUsername;
  final String version;
  final String summary;
  final String license;
  final List<String> tags;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => _$StoredModuleDtoToJson(this);
}
