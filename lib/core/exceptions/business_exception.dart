import 'package:vehicle_management/core/enums/business_error_code.dart';

class BusinessException implements Exception {
  const BusinessException(this.code, this.message, {this.cause});

  final BusinessErrorCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'BusinessException(${code.name}): $message';
}
