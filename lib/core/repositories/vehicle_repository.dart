import 'package:vehicle_management/core/entities/vehicle.dart';

abstract class VehicleRepository {
  Future<Vehicle> add(Vehicle vehicle);

  Future<bool> update(Vehicle vehicle);

  Future<bool> delete(int id);

  Future<Vehicle?> getById(int id);

  Future<List<Vehicle>> search(String? term);
}