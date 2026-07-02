// lib/core/data/models/category_model.dart
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

@JsonSerializable()
class CategoryModel extends Equatable {
  final String? $id;
  final String? name_fa;
  final String? type; // 'menu' یا 'portfolio'
  final bool? is_active;
  final String? profile_id;
  final String? $createdAt;
  final String? $updatedAt;

  const CategoryModel({
    this.$id,
    this.name_fa,
    this.type,
    this.is_active,
    this.profile_id,
    this.$createdAt,
    this.$updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);

  @override
  List<Object?> get props => [$id, name_fa, type];
}

@JsonSerializable()
class CategoryItemModel extends Equatable {
  final String? $id;
  final String? title;
  final String? description;
  final String? image_url;
  final String? price;
  final String? click_url;
  final bool? is_active;
  final String? profile_category_id;
  final String? profile_id;
  final String? $createdAt;
  final String? $updatedAt;

  const CategoryItemModel({
    this.$id,
    this.title,
    this.description,
    this.image_url,
    this.price,
    this.click_url,
    this.is_active,
    this.profile_category_id,
    this.profile_id,
    this.$createdAt,
    this.$updatedAt,
  });

  factory CategoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryItemModelToJson(this);

  @override
  List<Object?> get props => [$id, title, price];
}