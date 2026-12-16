import 'package:material_ui/material_ui.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/entities/car.dart';
import 'package:vehicle_management/core/entities/motorcycle.dart';
import 'package:vehicle_management/core/entities/truck.dart';

class VehicleTypeNames {
  const VehicleTypeNames._();

  static String displayName(VehicleType type) {
    return switch (type) {
      VehicleType.car => 'Carro',
      VehicleType.motorcycle => 'Moto',
      VehicleType.truck => 'Caminhão',
    };
  }

  static IconData icon(VehicleType type) {
    return switch (type) {
      VehicleType.car => Icons.directions_car,
      VehicleType.motorcycle => Icons.two_wheeler,
      VehicleType.truck => Icons.local_shipping,
    };
  }

  static String specificInfo(Vehicle vehicle) {
    return switch (vehicle) {
      Car() => '${vehicle.doors} portas',
      Motorcycle() => '${vehicle.engineCapacity} cc',
      Truck() => '${_formatNumber(vehicle.loadCapacity)} kg',
      _ => '',
    };
  }

  static String _formatNumber(double value) {
    return value == value.truncateToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2).replaceAll('.', ',');
  }
}
