import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/repositories/brand_repository.dart';

class BrandService {
  BrandService(this._repository);

  final BrandRepository _repository;

  Future<Brand> add(Brand brand) async {
    return _repository.add(_normalizeAndValidate(brand));
  }

  Future<void> update(Brand brand) async {
    final bool updated = await _repository.update(_normalizeAndValidate(brand));

    if (!updated) {
      throw const BusinessException(
        BusinessErrorCode.brandNotFound,
        'Brand not found.',
      );
    }
  }

  Future<void> delete(int id) async {
    final bool deleted = await _repository.delete(id);

    if (!deleted) {
      throw const BusinessException(
        BusinessErrorCode.brandNotFound,
        'Brand not found.',
      );
    }
  }

  Future<Brand?> getById(int id) => _repository.getById(id);

  Future<List<Brand>> getAll() => _repository.getAll();

  Brand _normalizeAndValidate(Brand brand) {
    final String name = brand.name.trim();

    if (name.isEmpty) {
      throw const BusinessException(
        BusinessErrorCode.brandNameRequired,
        'Brand name is required.',
      );
    }

    return brand.copyWith(name: name);
  }
}