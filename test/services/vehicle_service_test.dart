import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vehicle_management/core/entities/car.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/repositories/vehicle_repository.dart';
import 'package:vehicle_management/core/services/vehicle_service.dart';

class MockVehicleRepository extends Mock implements VehicleRepository {}

void main() {
  late MockVehicleRepository repository;
  late VehicleService service;

  setUpAll(() {
    registerFallbackValue(
        const Car(
          licensePlate: 'ABC1D23',
          model: 'fallback',
          year: 2026,
          brandId: 1,
          doors: 4,
        ),
      );
  });

  setUp(() {
    repository = MockVehicleRepository();
    service = VehicleService(repository);
  });

  test('add without brand throws vehicleBrandRequired and skips repository',
      () async {
    const Vehicle vehicle = Car(
      licensePlate: 'ABC1D23',
      model: 'Civic',
      year: 2026,
      brandId: 0,
      doors: 4,
    );

    await expectLater(
      service.add(vehicle),
      throwsA(
        isA<BusinessException>().having(
          (e) => e.code,
          'code',
          BusinessErrorCode.vehicleBrandRequired,
        ),
      ),
    );

    verifyNever(() => repository.add(any()));
  });
}