// lib/core/data/models/category_model.dart
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

@JsonSerializable()
class CategoryModel extends Equatable {
  @JsonKey(name: 'id')  // ✅ تغییر از '$id' به 'id'
  final String? id;

  @JsonKey(name: 'name_fa')
  final String? nameFa;

  @JsonKey(name: 'type')
  final String? type;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  @JsonKey(name: 'profiles_id')  // ✅ تغییر: profile_id → profiles_id
  final String? profileId;

  @JsonKey(name: 'createdAt')  // ✅ تغییر از '$createdAt' به 'createdAt'
  final String? createdAt;

  @JsonKey(name: 'updatedAt')  // ✅ تغییر از '$updatedAt' به 'updatedAt'
  final String? updatedAt;

  const CategoryModel({
    this.id,
    this.nameFa,
    this.type,
    this.isActive,
    this.profileId,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);

  @override
  List<Object?> get props => [id, nameFa, type];
}

@JsonSerializable()
class CategoryItemModel extends Equatable {
  @JsonKey(name: 'id')  // ✅ تغییر از '$id' به 'id'
  final String? id;

  @JsonKey(name: 'title')
  final String? title;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'image_url')
  final String? imageUrl;

  @JsonKey(name: 'price')
  final String? price;

  @JsonKey(name: 'click_url')
  final String? clickUrl;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  @JsonKey(name: 'profile_categories_id')  // ✅ تغییر: profile_category_id → profile_categories_id
  final String? profileCategoryId;

  @JsonKey(name: 'profiles_id')  // ✅ تغییر: profile_id → profiles_id
  final String? profileId;

  @JsonKey(name: 'createdAt')  // ✅ تغییر از '$createdAt' به 'createdAt'
  final String? createdAt;

  @JsonKey(name: 'updatedAt')  // ✅ تغییر از '$updatedAt' به 'updatedAt'
  final String? updatedAt;

  const CategoryItemModel({
    this.id,
    this.title,
    this.description,
    this.imageUrl,
    this.price,
    this.clickUrl,
    this.isActive,
    this.profileCategoryId,
    this.profileId,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryItemModelToJson(this);

  @override
  List<Object?> get props => [id, title, price];
}