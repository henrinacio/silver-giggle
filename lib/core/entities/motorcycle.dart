import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';

class Motorcycle extends Vehicle {
  const Motorcycle({
    super.id,
    required super.licensePlate,
    required super.model,
    required super.year,
    required super.brandId,
    super.brand,
    required this.engineCapacity,
  });

  final int engineCapacity;

  @override
  VehicleType get type => VehicleType.motorcycle;

  Motorcycle copyWith({
    int? id,
    String? licensePlate,
    String? model,
    int? year,
    int? brandId,
    Brand? brand,
    int? engineCapacity,
  }) {
    return Motorcycle(
      id: id ?? this.id,
      licensePlate: licensePlate ?? this.licensePlate,
      model: model ?? this.model,
      year: year ?? this.year,
      brandId: brandId ?? this.brandId,
      brand: brand ?? this.brand,
      engineCapacity: engineCapacity ?? this.engineCapacity,
    );
  }
}