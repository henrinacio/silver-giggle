import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/entities/car.dart';
import 'package:vehicle_management/core/entities/motorcycle.dart';
import 'package:vehicle_management/core/entities/truck.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/core/services/brand_service.dart';
import 'package:vehicle_management/ui/helpers/error_messages.dart';
import 'package:vehicle_management/ui/helpers/vehicle_type_names.dart';
import 'package:vehicle_management/ui/state/vehicles_controller.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  late final TextEditingController _licensePlateController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _specificController;

  List<Brand> _brands = const [];
  int? _brandId;
  VehicleType _type = VehicleType.car;

  bool _isLoadingBrands = true;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    final Vehicle? vehicle = widget.vehicle;

    _licensePlateController = TextEditingController(text: vehicle?.licensePlate ?? '');
    _modelController = TextEditingController(text: vehicle?.model ?? '');
    _yearController = TextEditingController(text: '${vehicle?.year ?? DateTime.now().year}');
    _specificController = TextEditingController(text: _initialSpecific(vehicle));

    if (vehicle != null) {
      _brandId = vehicle.brandId;
      _type = vehicle.type;
    }

    _loadBrands();
  }

  String _initialSpecific(Vehicle? vehicle) {
    return switch (vehicle) {
      Car() => '${vehicle.doors}',
      Motorcycle() => '${vehicle.engineCapacity}',
      Truck() => '${vehicle.loadCapacity}',
      _ => '',
    };
  }

  Future<void> _loadBrands() async {
    final BrandService service = context.read<BrandService>();
    final AppLogger logger = context.read<AppLogger>();

    try {
      final List<Brand> brands = await service.getAll();

      if (!mounted) {
        return;
      }

      setState(() {
        _brands = brands;
        _isLoadingBrands = false;
      });
    } catch (error, stackTrace) {
      logger.error('Failed to load brands for the vehicle form', error: error, stackTrace: stackTrace);

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingBrands = false;
        _errorMessage = ErrorMessages.unexpected;
      });
    }
  }

  @override
  void dispose() {
    _licensePlateController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _specificController.dispose();
    super.dispose();
  }

  String get _specificLabel => switch (_type) {
        VehicleType.car => 'Portas',
        VehicleType.motorcycle => 'Cilindradas (cc)',
        VehicleType.truck => 'Carga (kg)',
      };

  Vehicle _buildVehicle() {
    final int? id = widget.vehicle?.id;
    final int brandId = _brandId ?? 0;
    final String licensePlate = _licensePlateController.text;
    final String model = _modelController.text;
    final int year = int.tryParse(_yearController.text.trim()) ?? 0;
    final String specific = _specificController.text.trim().replaceAll(',', '.');

    return switch (_type) {
      VehicleType.car => Car(
          id: id,
          licensePlate: licensePlate,
          model: model,
          year: year,
          brandId: brandId,
          doors: int.tryParse(specific) ?? 0,
        ),
      VehicleType.motorcycle => Motorcycle(
          id: id,
          licensePlate: licensePlate,
          model: model,
          year: year,
          brandId: brandId,
          engineCapacity: int.tryParse(specific) ?? 0,
        ),
      VehicleType.truck => Truck(
          id: id,
          licensePlate: licensePlate,
          model: model,
          year: year,
          brandId: brandId,
          loadCapacity: double.tryParse(specific) ?? 0,
        ),
    };
  }

  Future<void> _save() async {
    final VehiclesController controller = context.read<VehiclesController>();
    final AppLogger logger = context.read<AppLogger>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final Vehicle vehicle = _buildVehicle();

      if (_isEditing) {
        await controller.update(vehicle);
      } else {
        await controller.add(vehicle);
      }

      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(_isEditing ? 'Veículo atualizado.' : 'Veículo criado.')));
    } on BusinessException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = ErrorMessages.fromException(error));
      }
    } catch (error, stackTrace) {
      logger.error('Failed to save vehicle', error: error, stackTrace: stackTrace);

      if (mounted) {
        setState(() => _errorMessage = ErrorMessages.unexpected);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar veículo' : 'Novo veículo'),
      ),
      body: _isLoadingBrands
          ? const Center(child: CircularProgressIndicator())
          : _brands.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Cadastre uma marca antes de cadastrar veículos.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _buildForm(),
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_isEditing)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Você está editando o veículo ${widget.vehicle!.licensePlate}',
            ),
          ),
        DropdownButtonFormField<int>(
          initialValue: _brandId,
          decoration: const InputDecoration(
            labelText: 'Marca',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final Brand brand in _brands)
              DropdownMenuItem<int>(value: brand.id, child: Text(brand.name)),
          ],
          onChanged: (int? value) => setState(() => _brandId = value),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<VehicleType>(
          initialValue: _type,
          decoration: InputDecoration(
            labelText: 'Tipo',
            border: const OutlineInputBorder(),
            helperText: _isEditing ? 'O tipo não pode ser alterado.' : null,
          ),
          items: [
            for (final VehicleType type in VehicleType.values)
              DropdownMenuItem<VehicleType>(
                value: type,
                child: Text(VehicleTypeNames.displayName(type)),
              ),
          ],
          onChanged: _isEditing
              ? null
              : (VehicleType? value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _type = value;
                    _specificController.clear();
                  });
                },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _licensePlateController,
          maxLength: 8,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Placa',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _modelController,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'Modelo',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _yearController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 4,
          decoration: const InputDecoration(
            labelText: 'Ano',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _specificController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _specificLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }
}
