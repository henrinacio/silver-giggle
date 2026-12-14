import 'package:vehicle_management/core/entities/brand.dart';

abstract class BrandRepository {
  Future<Brand> add(Brand brand);

  Future<bool> update(Brand brand);

  Future<bool> delete(int id);

  Future<Brand?> getById(int id);

  Future<List<Brand>> getAll();
}