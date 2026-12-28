import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class NewReliefRequestInput {
  const NewReliefRequestInput({
    required this.title,
    required this.description,
    required this.location,
    required this.beneficiariesCount,
    required this.category,
    required this.urgency,
  });

  final String title;
  final String description;
  final String location;
  final int beneficiariesCount;
  final ReliefCategory category;
  final ReliefUrgency urgency;
}

class CreateReliefRequestSheet extends StatefulWidget {
  const CreateReliefRequestSheet({super.key});

  static Future<NewReliefRequestInput?> show(BuildContext context) {
    return showModalBottomSheet<NewReliefRequestInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const CreateReliefRequestSheet(),
    );
  }

  @override
  State<CreateReliefRequestSheet> createState() =>
      _CreateReliefRequestSheetState();
}

class _CreateReliefRequestSheetState extends State<CreateReliefRequestSheet> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _peopleController = TextEditingController(text: '10');
  final _descriptionController = TextEditingController();

  ReliefCategory _category = ReliefCategory.food;
  ReliefUrgency _urgency = ReliefUrgency.high;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _peopleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final location = _locationController.text.trim();
    final count = int.tryParse(_peopleController.text.trim()) ?? 0;

    if (title.isEmpty) {
      setState(() => _errorText = 'Enter a request title.');
      return;
    }
    if (location.isEmpty) {
      setState(() => _errorText = 'Enter the affected location.');
      return;
    }
    if (count <= 0) {
      setState(() => _errorText = 'Enter a valid number of people.');
      return;
    }

    Navigator.of(context).pop(
      NewReliefRequestInput(
        title: title,
        description: _descriptionController.text.trim(),
        location: location,
        beneficiariesCount: count,
        category: _category,
        urgency: _urgency,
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
            Text('New relief request', style: theme.textTheme.titleLarge),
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
              label: 'Title',
              hintText: 'e.g. Emergency blankets needed',
              controller: _titleController,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Location',
              hintText: 'Ward, shelter, or landmark',
              controller: _locationController,
              prefixIcon: Icons.location_on_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'People impacted',
              hintText: 'e.g. 25',
              controller: _peopleController,
              prefixIcon: Icons.groups_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Details',
              hintText: 'Quantities, access notes, or special needs...',
              controller: _descriptionController,
              maxLines: 2,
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
            const SizedBox(height: AppSpacing.md),
            Text('Urgency', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ReliefUrgency>(
              segments: const [
                ButtonSegment(value: ReliefUrgency.low, label: Text('Low')),
                ButtonSegment(value: ReliefUrgency.medium, label: Text('Med')),
                ButtonSegment(value: ReliefUrgency.high, label: Text('High')),
                ButtonSegment(
                  value: ReliefUrgency.critical,
                  label: Text('Crit'),
                ),
              ],
              selected: {_urgency},
              onSelectionChanged: (selection) {
                setState(() => _urgency = selection.first);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Submit request',
              icon: Icons.send_outlined,
              fullWidth: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
