import 'package:vehicle_management/core/entities/car.dart';
import 'package:vehicle_management/core/entities/motorcycle.dart';
import 'package:vehicle_management/core/entities/truck.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/repositories/vehicle_repository.dart';

class VehicleService {
  VehicleService(this._repository);

  final VehicleRepository _repository;

  Future<Vehicle> add(Vehicle vehicle) async {
    return _repository.add(_normalizeAndValidate(vehicle));
  }

  Future<void> update(Vehicle vehicle) async {
    final bool updated = await _repository.update(_normalizeAndValidate(vehicle));

    if (!updated) {
      throw const BusinessException(
        BusinessErrorCode.vehicleNotFound,
        'Vehicle not found.',
      );
    }
  }

  Future<void> delete(int id) async {
    final bool deleted = await _repository.delete(id);

    if (!deleted) {
      throw const BusinessException(
        BusinessErrorCode.vehicleNotFound,
        'Vehicle not found.',
      );
    }
  }

  Future<Vehicle?> getById(int id) => _repository.getById(id);

  Future<List<Vehicle>> search(String? term) {
    return _repository.search(term?.trim());
  }

  Vehicle _normalizeAndValidate(Vehicle vehicle) {
    final String model = vehicle.model.trim();
    final String licensePlate = _normalizeLicensePlate(vehicle.licensePlate);

    if (vehicle.brandId <= 0) {
      throw const BusinessException(
        BusinessErrorCode.vehicleBrandRequired,
        'Brand is required.',
      );
    }

    if (model.isEmpty) {
      throw const BusinessException(
        BusinessErrorCode.vehicleModelRequired,
        'Model is required.',
      );
    }

    if (licensePlate.isEmpty) {
      throw const BusinessException(
        BusinessErrorCode.vehicleLicensePlateRequired,
        'License plate is required.',
      );
    }

    return switch (vehicle) {
      Car() => vehicle.copyWith(model: model, licensePlate: licensePlate),
      Motorcycle() => vehicle.copyWith(model: model, licensePlate: licensePlate),
      Truck() => vehicle.copyWith(model: model, licensePlate: licensePlate),
      _ => throw StateError('Unsupported vehicle type: ${vehicle.runtimeType}'),
    };
  }

  String _normalizeLicensePlate(String value) {
    return value.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }
}