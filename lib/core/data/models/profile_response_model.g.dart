// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileModel _$ProfileModelFromJson(Map<String, dynamic> json) => ProfileModel(
      fullname: json['fullname'] as String?,
      brand_name: json['brand_name'] as String?,
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      logo_url: json['logo_url'] as String?,
      path_url: json['path_url'] as String?,
      domain_url: json['domain_url'] as String?,
      id: json['id'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      page_type: ProfileModel._pageTypeFromJson(json['page_type']),
      expire_date: json['expire_date'] as String?,
      change_logo_color: json['change_logo_color'] as bool?,
      save_contact: json['save_contact'] as bool?,
      view_phone_number: json['view_phone_number'] as bool?,
      fonts:
          (json['fonts'] as List<dynamic>?)?.map((e) => e as String).toList(),
      bank_cards: (json['bank_cards'] as List<dynamic>?)
          ?.map((e) => BankCardModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      custom: (json['custom'] as List<dynamic>?)
          ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      address: (json['address'] as List<dynamic>?)
          ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      links: json['links'] == null
          ? null
          : ProfileLinksModel.fromJson(json['links'] as Map<String, dynamic>),
      banners: (json['banners'] as List<dynamic>?)
          ?.map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      certificates: (json['certificates'] as List<dynamic>?)
          ?.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProfileModelToJson(ProfileModel instance) =>
    <String, dynamic>{
      'fullname': instance.fullname,
      'brand_name': instance.brand_name,
      'bio': instance.bio,
      'phone': instance.phone,
      'logo_url': instance.logo_url,
      'path_url': instance.path_url,
      'domain_url': instance.domain_url,
      'id': instance.id,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'page_type': ProfileModel._pageTypeToJson(instance.page_type),
      'expire_date': instance.expire_date,
      'change_logo_color': instance.change_logo_color,
      'save_contact': instance.save_contact,
      'view_phone_number': instance.view_phone_number,
      'fonts': instance.fonts,
      'bank_cards': instance.bank_cards,
      'custom': instance.custom,
      'address': instance.address,
      'links': instance.links,
      'banners': instance.banners,
      'certificates': instance.certificates,
    };

ProfileLinksModel _$ProfileLinksModelFromJson(Map<String, dynamic> json) =>
    ProfileLinksModel(
      social: (json['social'] as List<dynamic>?)
          ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      audio: (json['audio'] as List<dynamic>?)
          ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      video: (json['video'] as List<dynamic>?)
          ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      messenger: (json['messenger'] as List<dynamic>?)
          ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProfileLinksModelToJson(ProfileLinksModel instance) =>
    <String, dynamic>{
      'social': instance.social,
      'audio': instance.audio,
      'video': instance.video,
      'messenger': instance.messenger,
    };

ProfileResponseModel _$ProfileResponseModelFromJson(
        Map<String, dynamic> json) =>
    ProfileResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      searchMethod: json['searchMethod'] as String?,
      profile: ProfileModel.fromJson(json['profile'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProfileResponseModelToJson(
        ProfileResponseModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'searchMethod': instance.searchMethod,
      'profile': instance.profile,
    };

BankCardModel _$BankCardModelFromJson(Map<String, dynamic> json) =>
    BankCardModel(
      profiles_id: json['profiles_id'] as String?,
      profile_id: json['profile_id'] as String?,
      card_number: json['card_number'] as String?,
      shaba_number: json['shaba_number'] as String?,
      icon_url: json['icon_url'] as String?,
      name_fa: json['name_fa'] as String?,
      fullname: json['fullname'] as String?,
      id: json['id'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$BankCardModelToJson(BankCardModel instance) =>
    <String, dynamic>{
      'profiles_id': instance.profiles_id,
      'profile_id': instance.profile_id,
      'card_number': instance.card_number,
      'shaba_number': instance.shaba_number,
      'icon_url': instance.icon_url,
      'name_fa': instance.name_fa,
      'fullname': instance.fullname,
      'id': instance.id,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

ProfileLinkModel _$ProfileLinkModelFromJson(Map<String, dynamic> json) =>
    ProfileLinkModel(
      profiles_id: json['profiles_id'] as String?,
      profile_id: json['profile_id'] as String?,
      icon_url: json['icon_url'] as String?,
      name_fa: json['name_fa'] as String?,
      link_url: json['link_url'] as String?,
      type: json['type'] as String?,
      visit: (json['visit'] as num?)?.toInt(),
      id: json['id'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$ProfileLinkModelToJson(ProfileLinkModel instance) =>
    <String, dynamic>{
      'profiles_id': instance.profiles_id,
      'profile_id': instance.profile_id,
      'icon_url': instance.icon_url,
      'name_fa': instance.name_fa,
      'link_url': instance.link_url,
      'type': instance.type,
      'visit': instance.visit,
      'id': instance.id,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => BannerModel(
      id: json['id'] as String?,
      profiles_id: json['profiles_id'] as String?,
      image_url: json['image_url'] as String?,
      link_url: json['link_url'] as String?,
      sort_order: (json['sort_order'] as num?)?.toInt(),
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$BannerModelToJson(BannerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profiles_id,
      'link_url': instance.link_url,
      'image_url': instance.image_url,
      'sort_order': instance.sort_order,
      'created_at': instance.createdAt,
    };

CertificateModel _$CertificateModelFromJson(Map<String, dynamic> json) =>
    CertificateModel(
      id: json['id'] as String?,
      profiles_id: json['profiles_id'] as String?,
      image_url: json['image_url'] as String?,
      name_fa: json['name_fa'] as String?,
      link_url: json['link_url'] as String?,
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$CertificateModelToJson(CertificateModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profiles_id,
      'image_url': instance.image_url,
      'name_fa': instance.name_fa,
      'link_url': instance.link_url,
      'created_at': instance.createdAt,
    };
