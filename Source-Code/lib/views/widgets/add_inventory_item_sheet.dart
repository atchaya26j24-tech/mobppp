import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class NewInventoryItemInput {
  const NewInventoryItemInput({
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.reorderThreshold,
    required this.location,
  });

  final String name;
  final ReliefCategory category;
  final int quantity;
  final String unit;
  final int reorderThreshold;
  final String location;
}

class AddInventoryItemSheet extends StatefulWidget {
  const AddInventoryItemSheet({super.key});

  static Future<NewInventoryItemInput?> show(BuildContext context) {
    return showModalBottomSheet<NewInventoryItemInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddInventoryItemSheet(),
    );
  }

  @override
  State<AddInventoryItemSheet> createState() => _AddInventoryItemSheetState();
}

class _AddInventoryItemSheetState extends State<AddInventoryItemSheet> {
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _quantityController = TextEditingController(text: '20');
  final _unitController = TextEditingController(text: 'units');
  final _thresholdController = TextEditingController(text: '10');

  ReliefCategory _category = ReliefCategory.water;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final location = _locationController.text.trim();
    final unit = _unitController.text.trim();
    final quantity = int.tryParse(_quantityController.text.trim());
    final threshold = int.tryParse(_thresholdController.text.trim());

    if (name.isEmpty) {
      setState(() => _errorText = 'Enter a supply name.');
      return;
    }
    if (location.isEmpty) {
      setState(() => _errorText = 'Enter a storage location.');
      return;
    }
    if (unit.isEmpty) {
      setState(() => _errorText = 'Enter a unit (e.g. crates, kits, packs).');
      return;
    }
    if (quantity == null || quantity < 0) {
      setState(() => _errorText = 'Enter a valid quantity (0 or more).');
      return;
    }
    if (threshold == null || threshold < 0) {
      setState(() => _errorText = 'Enter a valid reorder threshold.');
      return;
    }

    Navigator.of(context).pop(
      NewInventoryItemInput(
        name: name,
        category: _category,
        quantity: quantity,
        unit: unit,
        reorderThreshold: threshold,
        location: location,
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
            Text('Add relief supply', style: theme.textTheme.titleLarge),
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
              label: 'Supply name',
              hintText: 'e.g. Water purification tablets',
              controller: _nameController,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Storage location',
              hintText: 'Depot, hub, or shelter store',
              controller: _locationController,
              prefixIcon: Icons.warehouse_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Quantity',
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: 'Unit',
                    controller: _unitController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Reorder threshold',
              hintText: 'Alert when stock drops to this level',
              controller: _thresholdController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Category', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: ReliefCategory.values.map((category) {
                return ChoiceChip(
                  label: Text(category.label),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Add supply',
              icon: Icons.add,
              fullWidth: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
