import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';

class Car extends Vehicle {
  const Car({
    super.id,
    required super.licensePlate,
    required super.model,
    required super.year,
    required super.brandId,
    super.brand,
    required this.doors,
  });

  final int doors;

  @override
  VehicleType get type => VehicleType.car;

  Car copyWith({
    int? id,
    String? licensePlate,
    String? model,
    int? year,
    int? brandId,
    Brand? brand,
    int? doors,
  }) {
    return Car(
      id: id ?? this.id,
      licensePlate: licensePlate ?? this.licensePlate,
      model: model ?? this.model,
      year: year ?? this.year,
      brandId: brandId ?? this.brandId,
      brand: brand ?? this.brand,
      doors: doors ?? this.doors,
    );
  }
}