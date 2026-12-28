import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class NewDeliveryStopInput {
  const NewDeliveryStopInput({
    required this.locationName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.supplySummary,
  });

  final String locationName;
  final String address;
  final double latitude;
  final double longitude;
  final String supplySummary;
}

class AddDeliveryStopSheet extends StatefulWidget {
  const AddDeliveryStopSheet({super.key});

  static Future<NewDeliveryStopInput?> show(BuildContext context) {
    return showModalBottomSheet<NewDeliveryStopInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddDeliveryStopSheet(),
    );
  }

  @override
  State<AddDeliveryStopSheet> createState() => _AddDeliveryStopSheetState();
}

class _AddDeliveryStopSheetState extends State<AddDeliveryStopSheet> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _supplyController = TextEditingController();
  final _latController = TextEditingController(text: '13.0600');
  final _lngController = TextEditingController(text: '80.2620');
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _supplyController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());

    if (name.isEmpty) {
      setState(() => _errorText = 'Enter a stop location name.');
      return;
    }
    if (lat == null || lat < -90 || lat > 90) {
      setState(() => _errorText = 'Enter a valid latitude (-90 to 90).');
      return;
    }
    if (lng == null || lng < -180 || lng > 180) {
      setState(() => _errorText = 'Enter a valid longitude (-180 to 180).');
      return;
    }

    Navigator.of(context).pop(
      NewDeliveryStopInput(
        locationName: name,
        address: _addressController.text.trim(),
        latitude: lat,
        longitude: lng,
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
            Text('Add delivery stop', style: theme.textTheme.titleLarge),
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
              label: 'Location name',
              hintText: 'e.g. Medical Hub East',
              controller: _nameController,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Address / landmark',
              hintText: 'Street or sector details',
              controller: _addressController,
              prefixIcon: Icons.location_on_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Supplies to drop',
              hintText: 'e.g. 15 water crates & blankets',
              controller: _supplyController,
              prefixIcon: Icons.local_shipping_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Latitude',
                    controller: _latController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: 'Longitude',
                    controller: _lngController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Add stop',
              icon: Icons.add_location_outlined,
              fullWidth: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
