import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/repositories/brand_repository.dart';
import 'package:vehicle_management/core/services/brand_service.dart';

class MockBrandRepository extends Mock implements BrandRepository {}

void main() {
  late MockBrandRepository repository;
  late BrandService service;

  setUpAll(() {
    registerFallbackValue(const Brand(name: 'fallback'));
  });

  setUp(() {
    repository = MockBrandRepository();
    service = BrandService(repository);
  });

  test('add with empty name throws brandNameRequired and skips repository',
      () async {
    await expectLater(
      service.add(const Brand(name: '   ')),
      throwsA(
        isA<BusinessException>().having(
          (e) => e.code,
          'code',
          BusinessErrorCode.brandNameRequired,
        ),
      ),
    );

    verifyNever(() => repository.add(any()));
  });
}