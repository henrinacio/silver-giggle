import 'package:vehicle_management/core/enums/vehicle_type.dart';

class VehicleTypeNames {
  const VehicleTypeNames._();

  static String displayName(VehicleType type) {
    return switch (type) {
      VehicleType.car => 'Carro',
      VehicleType.motorcycle => 'Moto',
      VehicleType.truck => 'Caminhão',
    };
  }
}