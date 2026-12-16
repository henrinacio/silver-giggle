import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/ui/helpers/error_messages.dart';
import 'package:vehicle_management/ui/helpers/vehicle_type_names.dart';
import 'package:vehicle_management/ui/screens/vehicle_form_screen.dart';
import 'package:vehicle_management/ui/state/vehicles_controller.dart';
import 'package:vehicle_management/ui/widgets/content_width.dart';
import 'package:vehicle_management/ui/widgets/empty_state.dart';
import 'package:vehicle_management/ui/widgets/theme_toggle_button.dart';

class VehiclesScreen extends StatelessWidget {
  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final VehiclesController controller = context.watch<VehiclesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Veículos'),
        actions: const [ThemeToggleButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'vehicles_fab',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar veículo'),
      ),
      body: ContentWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: controller.onSearchChanged,
                decoration: const InputDecoration(
                  labelText: 'Buscar por modelo ou placa',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.load,
                child: _buildBody(context, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, VehiclesController controller) {
    if (controller.isLoading && controller.vehicles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.hasLoadError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Não foi possível carregar os veículos',
        message: ErrorMessages.unexpected,
        actionLabel: 'Tentar novamente',
        onAction: controller.load,
      );
    }

    if (controller.vehicles.isEmpty) {
      final bool searching = controller.term.trim().isNotEmpty;

      return searching
          ? const EmptyState(
              icon: Icons.search_off,
              title: 'Nenhum veículo encontrado',
              message: 'Tente buscar por outro modelo ou placa.',
            )
          : EmptyState(
              icon: Icons.directions_car_outlined,
              title: 'Nenhum veículo cadastrado',
              message: 'Cadastre o primeiro veículo para vê-lo aqui.',
              actionLabel: 'Cadastrar primeiro veículo',
              onAction: () => _openForm(context),
            );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
      itemCount: controller.vehicles.length,
      itemBuilder: (context, index) {
        final Vehicle vehicle = controller.vehicles[index];
        final ColorScheme colors = Theme.of(context).colorScheme;

        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            leading: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Icon(VehicleTypeNames.icon(vehicle.type)),
            ),
            title: Text('${vehicle.brand?.name ?? '-'} ${vehicle.model}'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      vehicle.licensePlate,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(VehicleTypeNames.displayName(vehicle.type)),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  Chip(
                    label: Text('${vehicle.year}'),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  Chip(
                    label: Text(VehicleTypeNames.specificInfo(vehicle)),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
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
