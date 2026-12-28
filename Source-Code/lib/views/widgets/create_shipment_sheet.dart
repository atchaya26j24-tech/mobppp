import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class NewShipmentInput {
  const NewShipmentInput({
    required this.destination,
    required this.recipientName,
    required this.driverName,
    required this.vehicleCode,
    required this.supplySummary,
  });

  final String destination;
  final String recipientName;
  final String driverName;
  final String vehicleCode;
  final String supplySummary;
}

class CreateShipmentSheet extends StatefulWidget {
  const CreateShipmentSheet({super.key});

  static Future<NewShipmentInput?> show(BuildContext context) {
    return showModalBottomSheet<NewShipmentInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const CreateShipmentSheet(),
    );
  }

  @override
  State<CreateShipmentSheet> createState() => _CreateShipmentSheetState();
}

class _CreateShipmentSheetState extends State<CreateShipmentSheet> {
  final _destinationController = TextEditingController();
  final _recipientController = TextEditingController();
  final _driverController = TextEditingController();
  final _vehicleController = TextEditingController(text: 'TN-01-REL-205');
  final _supplyController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _destinationController.dispose();
    _recipientController.dispose();
    _driverController.dispose();
    _vehicleController.dispose();
    _supplyController.dispose();
    super.dispose();
  }

  void _submit() {
    final destination = _destinationController.text.trim();
    final driver = _driverController.text.trim();
    if (destination.isEmpty) {
      setState(() => _errorText = 'Enter a destination.');
      return;
    }
    if (driver.isEmpty) {
      setState(() => _errorText = 'Enter an assigned driver name.');
      return;
    }

    Navigator.of(context).pop(
      NewShipmentInput(
        destination: destination,
        recipientName: _recipientController.text.trim(),
        driverName: driver,
        vehicleCode: _vehicleController.text.trim(),
        supplySummary: _supplyController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Dispatch new shipment', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            if (_errorText != null) ...[
              Text(
                _errorText!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppTextField(
              label: 'Destination',
              hintText: 'e.g. South Relief Shelter',
              controller: _destinationController,
              prefixIcon: Icons.location_on_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Driver name',
              hintText: 'e.g. Vikram Dev',
              controller: _driverController,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Recipient',
                    hintText: 'Site coordinator',
                    controller: _recipientController,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: 'Vehicle',
                    controller: _vehicleController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Supplies',
              hintText: 'e.g. 20 water crates & blankets',
              controller: _supplyController,
              prefixIcon: Icons.inventory_2_outlined,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Dispatch shipment',
              icon: Icons.local_shipping_outlined,
              fullWidth: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
