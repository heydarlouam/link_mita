// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      id: json['id'] as String?,
      nameFa: json['name_fa'] as String?,
      type: json['type'] as String?,
      isActive: json['is_active'] as bool?,
      profileId: json['profiles_id'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_fa': instance.nameFa,
      'type': instance.type,
      'is_active': instance.isActive,
      'profiles_id': instance.profileId,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

CategoryItemModel _$CategoryItemModelFromJson(Map<String, dynamic> json) =>
    CategoryItemModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      price: json['price'] as String?,
      clickUrl: json['click_url'] as String?,
      isActive: json['is_active'] as bool?,
      profileCategoryId: json['profile_categories_id'] as String?,
      profileId: json['profiles_id'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$CategoryItemModelToJson(CategoryItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'image_url': instance.imageUrl,
      'price': instance.price,
      'click_url': instance.clickUrl,
      'is_active': instance.isActive,
      'profile_categories_id': instance.profileCategoryId,
      'profiles_id': instance.profileId,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
