import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';

abstract class Vehicle {
  const Vehicle({
    this.id,
    required this.licensePlate,
    required this.model,
    required this.year,
    required this.brandId,
    this.brand,
  });

  final int? id;
  final String licensePlate;
  final String model;
  final int year;
  final int brandId;
  final Brand? brand;

  VehicleType get type;
}