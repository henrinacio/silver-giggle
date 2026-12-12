import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';

class Truck extends Vehicle {
  const Truck({
    super.id,
    required super.licensePlate,
    required super.model,
    required super.year,
    required super.brandId,
    super.brand,
    required this.loadCapacity,
  });

  final double loadCapacity;

  @override
  VehicleType get type => VehicleType.truck;

  Truck copyWith({
    int? id,
    String? licensePlate,
    String? model,
    int? year,
    int? brandId,
    Brand? brand,
    double? loadCapacity,
  }) {
    return Truck(
      id: id ?? this.id,
      licensePlate: licensePlate ?? this.licensePlate,
      model: model ?? this.model,
      year: year ?? this.year,
      brandId: brandId ?? this.brandId,
      brand: brand ?? this.brand,
      loadCapacity: loadCapacity ?? this.loadCapacity,
    );
  }
}