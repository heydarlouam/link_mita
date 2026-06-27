import 'package:equatable/equatable.dart';

class DomainResponseModel extends Equatable {
  final String type;
  final String value;
  final Map<String, dynamic> data;  // کل پاسخ را نگه می‌دارد
  final int statusCode;
  final bool isSuccess;

  const DomainResponseModel({
    required this.type,
    required this.value,
    required this.data,
    required this.statusCode,
    required this.isSuccess,
  });

  factory DomainResponseModel.fromJson(Map<String, dynamic> json) {
    return DomainResponseModel(
      type: json['type'] ?? 'domain',
      value: json['value'] ?? '',
      data: json,  // ← کل json را به عنوان data ذخیره کن
      statusCode: json['statusCode'] ?? 200,
      isSuccess: json['isSuccess'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'value': value,
      'data': data,
      'statusCode': statusCode,
      'isSuccess': isSuccess,
    };
  }

  @override
  List<Object?> get props => [type, value, statusCode, isSuccess];
}