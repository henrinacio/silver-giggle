import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/core/services/vehicle_service.dart';

class VehiclesController extends ChangeNotifier {
  VehiclesController(this._service, this._logger);

  final VehicleService _service;
  final AppLogger _logger;

  static const Duration _debounce = Duration(milliseconds: 300);

  List<Vehicle> _vehicles = const [];
  String _term = '';
  bool _isLoading = false;
  Object? _loadError;
  Timer? _debounceTimer;
  int _requestId = 0;

  List<Vehicle> get vehicles => _vehicles;
  String get term => _term;
  bool get isLoading => _isLoading;
  bool get hasLoadError => _loadError != null;

  Future<void> load() async {
    final int requestId = ++_requestId;
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      final List<Vehicle> result = await _service.search(_term);

      if (requestId != _requestId) {
        return;
      }

      _vehicles = result;
    } catch (error, stackTrace) {
      if (requestId != _requestId) {
        return;
      }

      _loadError = error;
      _logger.error('Failed to load vehicles', error: error, stackTrace: stackTrace);
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void onSearchChanged(String value) {
    _term = value;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, load);
  }

  Future<void> add(Vehicle vehicle) async {
    await _service.add(vehicle);
    await load();
  }

  Future<void> update(Vehicle vehicle) async {
    await _service.update(vehicle);
    await load();
  }

  Future<void> delete(int id) async {
    await _service.delete(id);
    await load();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
