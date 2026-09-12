// lib/core/data/models/profile_response_model.dart
import 'package:json_annotation/json_annotation.dart';

part 'profile_response_model.g.dart';

enum PageType {
  @JsonValue('menu')
  menu,
  @JsonValue('portfolio')
  portfolio,
  @JsonValue('reserve')
  reserve,
  @JsonValue('Empty')
  empty,
}

@JsonSerializable()
class ProfileModel {
  final String? fullname;
  final String? brand_name;
  final String? bio;
  final String? phone;
  final String? logo_url;
  final String? path_url;
  final String? domain_url;

  // ⬇️ پشتیبانی از هر دو فرمت
  @JsonKey(name: 'id')  // برای Supabase
  final String? id;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  @JsonKey(fromJson: _pageTypeFromJson, toJson: _pageTypeToJson)
  final List<PageType>? page_type;

  final String? expire_date;
  final bool? change_logo_color;
  final bool? save_contact;
  final bool? view_phone_number;

  /// فونت پروفایل از سرور — مثلاً ["vazir"]
  final List<String>? fonts;

  final List<BankCardModel>? bank_cards;
  final List<ProfileLinkModel>? custom;
  final List<ProfileLinkModel>? address;
  final ProfileLinksModel? links;

  // 🆕 بخش‌های جدید
  final List<BannerModel>? banners;
  final List<CertificateModel>? certificates;

  ProfileModel({
    this.fullname,
    this.brand_name,
    this.bio,
    this.phone,
    this.logo_url,
    this.path_url,
    this.domain_url,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.page_type,
    this.expire_date,
    this.change_logo_color,
    this.save_contact,
    this.view_phone_number,
    this.fonts,
    this.bank_cards,
    this.custom,
    this.address,
    this.links,
    this.banners,          // 🆕
    this.certificates,     // 🆕
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // ⬇️ پشتیبانی از هر دو فرمت (Appwrite + Supabase)
    final normalized = <String, dynamic>{...json};

    // اگه $id داشت، به id تبدیل کن
    if (normalized['\$id'] != null && normalized['id'] == null) {
      normalized['id'] = normalized['\$id'];
    }
    if (normalized['\$createdAt'] != null && normalized['created_at'] == null) {
      normalized['created_at'] = normalized['\$createdAt'];
    }
    if (normalized['\$updatedAt'] != null && normalized['updated_at'] == null) {
      normalized['updated_at'] = normalized['\$updatedAt'];
    }

    // اگه profile_id داشت، به profiles_id تبدیل کن
    if (normalized['profile_id'] != null && normalized['profiles_id'] == null) {
      normalized['profiles_id'] = normalized['profile_id'];
    }

    return _$ProfileModelFromJson(normalized);
  }

  Map<String, dynamic> toJson() => _$ProfileModelToJson(this);

  static List<PageType>? _pageTypeFromJson(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final types =
      value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
      return types.map((s) {
        switch (s) {
          case 'menu':
            return PageType.menu;
          case 'portfolio':
            return PageType.portfolio;
          case 'reserve':
            return PageType.reserve;
          case 'Empty':
            return PageType.empty;
          default:
            return PageType.empty;
        }
      }).toList();
    } else if (value is List) {
      return value.map((e) {
        if (e is String) {
          switch (e) {
            case 'menu':
              return PageType.menu;
            case 'portfolio':
              return PageType.portfolio;
            case 'reserve':
              return PageType.reserve;
            case 'Empty':
              return PageType.empty;
            default:
              return PageType.empty;
          }
        }
        return PageType.empty;
      }).toList();
    }
    return null;
  }

  static dynamic _pageTypeToJson(List<PageType>? value) {
    if (value == null) return null;
    return value.map((e) => e.toString().split('.').last).toList();
  }
}

@JsonSerializable()
class ProfileLinksModel {
  final List<ProfileLinkModel>? social;
  final List<ProfileLinkModel>? audio;
  final List<ProfileLinkModel>? video;
  final List<ProfileLinkModel>? messenger;

  ProfileLinksModel({
    this.social,
    this.audio,
    this.video,
    this.messenger,
  });

  factory ProfileLinksModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileLinksModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileLinksModelToJson(this);
}

@JsonSerializable()
class ProfileResponseModel {
  final bool success;
  final String message;
  final String? searchMethod;
  final ProfileModel profile;

  ProfileResponseModel({
    required this.success,
    required this.message,
    this.searchMethod,
    required this.profile,
  });

  factory ProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileResponseModelToJson(this);
}

@JsonSerializable()
class BankCardModel {
  // ⬇️ پشتیبانی از هر دو فرمت
  @JsonKey(name: 'profiles_id')
  final String? profiles_id;

  @JsonKey(name: 'profile_id')
  final String? profile_id;

  final String? card_number;
  final String? shaba_number;
  final String? icon_url;
  final String? name_fa;
  final String? fullname;

  @JsonKey(name: 'id')
  final String? id;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  BankCardModel({
    this.profiles_id,
    this.profile_id,
    this.card_number,
    this.shaba_number,
    this.icon_url,
    this.name_fa,
    this.fullname,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory BankCardModel.fromJson(Map<String, dynamic> json) {
    final normalized = <String, dynamic>{...json};

    // اگه $id داشت، به id تبدیل کن
    if (normalized['\$id'] != null && normalized['id'] == null) {
      normalized['id'] = normalized['\$id'];
    }
    // اگه profile_id داشت، به profiles_id تبدیل کن
    if (normalized['profile_id'] != null && normalized['profiles_id'] == null) {
      normalized['profiles_id'] = normalized['profile_id'];
    }
    if (normalized['\$createdAt'] != null && normalized['created_at'] == null) {
      normalized['created_at'] = normalized['\$createdAt'];
    }

    return _$BankCardModelFromJson(normalized);
  }

  Map<String, dynamic> toJson() => _$BankCardModelToJson(this);
}

@JsonSerializable()
class ProfileLinkModel {
  // ⬇️ پشتیبانی از هر دو فرمت
  @JsonKey(name: 'profiles_id')
  final String? profiles_id;

  @JsonKey(name: 'profile_id')
  final String? profile_id;

  final String? icon_url;
  final String? name_fa;
  final String? link_url;
  final String? type;
  final int? visit;

  @JsonKey(name: 'id')
  final String? id;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  ProfileLinkModel({
    this.profiles_id,
    this.profile_id,
    this.icon_url,
    this.name_fa,
    this.link_url,
    this.type,
    this.visit,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory ProfileLinkModel.fromJson(Map<String, dynamic> json) {
    final normalized = <String, dynamic>{...json};

    // اگه $id داشت، به id تبدیل کن
    if (normalized['\$id'] != null && normalized['id'] == null) {
      normalized['id'] = normalized['\$id'];
    }
    // اگه profile_id داشت، به profiles_id تبدیل کن
    if (normalized['profile_id'] != null && normalized['profiles_id'] == null) {
      normalized['profiles_id'] = normalized['profile_id'];
    }
    if (normalized['\$createdAt'] != null && normalized['created_at'] == null) {
      normalized['created_at'] = normalized['\$createdAt'];
    }

    return _$ProfileLinkModelFromJson(normalized);
  }

  Map<String, dynamic> toJson() => _$ProfileLinkModelToJson(this);
}

// ============================================
// 🆕 BannerModel
// ============================================
@JsonSerializable()
class BannerModel {
  @JsonKey(name: 'id')
  final String? id;

  @JsonKey(name: 'profiles_id')
  final String? profiles_id;
  final String? link_url;
  final String? image_url;
  final int? sort_order;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  BannerModel({
    this.id,
    this.profiles_id,
    this.image_url,
    this.link_url,
    this.sort_order,
    this.createdAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      _$BannerModelFromJson(json);

  Map<String, dynamic> toJson() => _$BannerModelToJson(this);
}

// ============================================
// 🆕 CertificateModel
// ============================================
@JsonSerializable()
class CertificateModel {
  @JsonKey(name: 'id')
  final String? id;

  @JsonKey(name: 'profiles_id')
  final String? profiles_id;

  final String? image_url;
  final String? name_fa;
  final String? link_url;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  CertificateModel({
    this.id,
    this.profiles_id,
    this.image_url,
    this.name_fa,
    this.link_url,
    this.createdAt,
  });

  factory CertificateModel.fromJson(Map<String, dynamic> json) =>
      _$CertificateModelFromJson(json);

  Map<String, dynamic> toJson() => _$CertificateModelToJson(this);
}