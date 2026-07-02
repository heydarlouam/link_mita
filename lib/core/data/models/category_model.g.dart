// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      $id: json[r'$id'] as String?,
      name_fa: json['name_fa'] as String?,
      type: json['type'] as String?,
      is_active: json['is_active'] as bool?,
      profile_id: json['profile_id'] as String?,
      $createdAt: json[r'$createdAt'] as String?,
      $updatedAt: json[r'$updatedAt'] as String?,
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      r'$id': instance.$id,
      'name_fa': instance.name_fa,
      'type': instance.type,
      'is_active': instance.is_active,
      'profile_id': instance.profile_id,
      r'$createdAt': instance.$createdAt,
      r'$updatedAt': instance.$updatedAt,
    };

CategoryItemModel _$CategoryItemModelFromJson(Map<String, dynamic> json) =>
    CategoryItemModel(
      $id: json[r'$id'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      image_url: json['image_url'] as String?,
      price: json['price'] as String?,
      click_url: json['click_url'] as String?,
      is_active: json['is_active'] as bool?,
      profile_category_id: json['profile_category_id'] as String?,
      profile_id: json['profile_id'] as String?,
      $createdAt: json[r'$createdAt'] as String?,
      $updatedAt: json[r'$updatedAt'] as String?,
    );

Map<String, dynamic> _$CategoryItemModelToJson(CategoryItemModel instance) =>
    <String, dynamic>{
      r'$id': instance.$id,
      'title': instance.title,
      'description': instance.description,
      'image_url': instance.image_url,
      'price': instance.price,
      'click_url': instance.click_url,
      'is_active': instance.is_active,
      'profile_category_id': instance.profile_category_id,
      'profile_id': instance.profile_id,
      r'$createdAt': instance.$createdAt,
      r'$updatedAt': instance.$updatedAt,
    };
