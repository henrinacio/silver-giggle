import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/ui/helpers/error_messages.dart';
import 'package:vehicle_management/ui/screens/brand_form_screen.dart';
import 'package:vehicle_management/ui/state/brands_controller.dart';
import 'package:vehicle_management/ui/widgets/content_width.dart';
import 'package:vehicle_management/ui/widgets/empty_state.dart';
import 'package:vehicle_management/ui/widgets/theme_toggle_button.dart';

class BrandsScreen extends StatelessWidget {
  const BrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandsController controller = context.watch<BrandsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcas'),
        actions: const [ThemeToggleButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'brands_fab',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar marca'),
      ),
      body: ContentWidth(
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: _buildBody(context, controller)
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, BrandsController controller) {
    if (controller.isLoading && controller.brands.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.hasLoadError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Não foi possível carregar as marcas',
        message: ErrorMessages.unexpected,
        actionLabel: 'Tentar novamente',
        onAction: controller.load,
      );
    }

    if (controller.brands.isEmpty) {
      return EmptyState(
        icon: Icons.label_outline,
        title: 'Nenhuma marca cadastrada',
        message: 'Cadastre uma marca para começar a registrar veículos.',
        actionLabel: 'Cadastrar primeira marca',
        onAction: () => _openForm(context),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: controller.brands.length,
      itemBuilder: (context, index) {
        final Brand brand = controller.brands[index];
        final String initial = brand.name.isEmpty ? '?' : brand.name[0].toUpperCase();

        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(initial)),
            title: Text(brand.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openForm(context, brand: brand),
                ),
                IconButton(
                  tooltip: 'Excluir',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, brand),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openForm(BuildContext context, {Brand? brand}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BrandFormScreen(brand: brand)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Brand brand) async {
    final BrandsController controller = context.read<BrandsController>();
    final AppLogger logger = context.read<AppLogger>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir marca'),
        content: Text('Deseja excluir a marca "${brand.name}"?'),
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
      await controller.delete(brand.id!);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('Veículo excluído.')));
    } on BusinessException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(ErrorMessages.fromException(error))));
    } catch (error, stackTrace) {
      logger.error('Failed to delete brand ${brand.id}', error: error, stackTrace: stackTrace);
      messenger.showSnackBar(const SnackBar(content: Text(ErrorMessages.unexpected)));
    }
  }
}
