import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/ui/helpers/error_messages.dart';
import 'package:vehicle_management/ui/helpers/vehicle_type_names.dart';
import 'package:vehicle_management/ui/screens/vehicle_form_screen.dart';
import 'package:vehicle_management/ui/state/vehicles_controller.dart';

class VehiclesScreen extends StatelessWidget {
  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final VehiclesController controller = context.watch<VehiclesController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Veículos')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'vehicles_fab',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar veículo'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: controller.onSearchChanged,
              decoration: const InputDecoration(
                labelText: 'Buscar por modelo ou placa',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildBody(context, controller)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, VehiclesController controller) {
    if (controller.isLoading && controller.vehicles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.hasLoadError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(ErrorMessages.unexpected, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: controller.load,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (controller.vehicles.isEmpty) {
      return Center(
        child: Text(
          controller.term.trim().isEmpty
              ? 'Nenhum veículo cadastrado.'
              : 'Nenhum veículo encontrado para a busca.',
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: controller.vehicles.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final Vehicle vehicle = controller.vehicles[index];
        return ListTile(
          title: Text('${vehicle.brand?.name ?? '-'} ${vehicle.model}'),
          subtitle: Text(
            '${VehicleTypeNames.displayName(vehicle.type)} - '
            '${vehicle.licensePlate} - ${vehicle.year}',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _openForm(context, vehicle: vehicle),
              ),
              IconButton(
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, vehicle),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openForm(BuildContext context, {Vehicle? vehicle}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VehicleFormScreen(vehicle: vehicle),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Vehicle vehicle) async {
    final VehiclesController controller = context.read<VehiclesController>();
    final AppLogger logger = context.read<AppLogger>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir veículo'),
        content: Text('Deseja excluir o veículo ${vehicle.licensePlate} (${vehicle.model})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await controller.delete(vehicle.id!);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('Veículo excluído.')));
    } on BusinessException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(ErrorMessages.fromException(error))));
    } catch (error, stackTrace) {
      logger.error('Failed to delete vehicle ${vehicle.id}', error: error, stackTrace: stackTrace);
      messenger.showSnackBar(const SnackBar(content: Text(ErrorMessages.unexpected)));
    }
  }
}
