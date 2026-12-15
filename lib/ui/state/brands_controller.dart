import 'package:flutter/foundation.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/core/services/brand_service.dart';

class BrandsController extends ChangeNotifier {
  BrandsController(this._service, this._logger);

  final BrandService _service;
  final AppLogger _logger;

  List<Brand> _brands = const [];
  bool _isLoading = false;
  Object? _loadError;

  List<Brand> get brands => _brands;
  bool get isLoading => _isLoading;
  bool get hasLoadError => _loadError != null;

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      _brands = await _service.getAll();
    } catch (error, stackTrace) {
      _loadError = error;
      _logger.error('Failed to load brands', error: error, stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> add(Brand brand) async {
    await _service.add(brand);
    await load();
  }

  Future<void> update(Brand brand) async {
    await _service.update(brand);
    await load();
  }

  Future<void> delete(int id) async {
    await _service.delete(id);
    await load();
  }
}
