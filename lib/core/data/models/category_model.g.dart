// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      $id: json['id'] as String?,
      name_fa: json['name_fa'] as String?,
      type: json['type'] as String?,
      is_active: json['is_active'] as bool?,
      profile_id: json['profiles_id'] as String?,
      $createdAt: json['created_at'] as String?,
      $updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.$id,
      'name_fa': instance.name_fa,
      'type': instance.type,
      'is_active': instance.is_active,
      'profiles_id': instance.profile_id,
      'created_at': instance.$createdAt,
      'updated_at': instance.$updatedAt,
    };

CategoryItemModel _$CategoryItemModelFromJson(Map<String, dynamic> json) =>
    CategoryItemModel(
      $id: json['id'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      image_url: json['image_url'] as String?,
      price: json['price'] as String?,
      click_url: json['click_url'] as String?,
      is_active: json['is_active'] as bool?,
      profile_category_id: json['profile_categories_id'] as String?,
      profile_id: json['profiles_id'] as String?,
      $createdAt: json['created_at'] as String?,
      $updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$CategoryItemModelToJson(CategoryItemModel instance) =>
    <String, dynamic>{
      'id': instance.$id,
      'title': instance.title,
      'description': instance.description,
      'image_url': instance.image_url,
      'price': instance.price,
      'click_url': instance.click_url,
      'is_active': instance.is_active,
      'profile_categories_id': instance.profile_category_id,
      'profiles_id': instance.profile_id,
      'created_at': instance.$createdAt,
      'updated_at': instance.$updatedAt,
    };
