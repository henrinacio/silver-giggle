import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/ui/helpers/error_messages.dart';
import 'package:vehicle_management/ui/state/brands_controller.dart';
import 'package:vehicle_management/ui/widgets/content_width.dart';

class BrandFormScreen extends StatefulWidget {
  const BrandFormScreen({super.key, this.brand});

  final Brand? brand;

  @override
  State<BrandFormScreen> createState() => _BrandFormScreenState();
}

class _BrandFormScreenState extends State<BrandFormScreen> {
  late final TextEditingController _nameController;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.brand != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.brand?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final BrandsController controller = context.read<BrandsController>();
    final AppLogger logger = context.read<AppLogger>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final Brand brand = Brand(id: widget.brand?.id, name: _nameController.text);

      if (_isEditing) {
        await controller.update(brand);
      } else {
        await controller.add(brand);
      }

      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(_isEditing ? 'Marca atualizada.' : 'Marca criada.')));
    } on BusinessException catch (error) {
      setState(() => _errorMessage = ErrorMessages.fromException(error));
    } catch (error, stackTrace) {
      logger.error('Failed to save brand', error: error, stackTrace: stackTrace);
      setState(() => _errorMessage = ErrorMessages.unexpected);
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
        title: Text(_isEditing ? 'Editar marca' : 'Nova marca'),
      ),
      body: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isEditing)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text('Você está editando a marca ${widget.brand!.name}'),
                ),
              TextField(
                controller: _nameController,
                maxLength: 100,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _isSaving ? null : _save(),
                decoration: InputDecoration(
                  labelText: 'Nome',
                  border: const OutlineInputBorder(),
                  errorText: _errorMessage,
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
          ),
        ),
      ),
    );
  }
}
