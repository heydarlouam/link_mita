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

  @override
  List<Object?> get props => [type, value, statusCode, isSuccess];
}