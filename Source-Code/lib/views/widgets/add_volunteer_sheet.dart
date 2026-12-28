import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/volunteer.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class NewVolunteerInput {
  const NewVolunteerInput({
    required this.fullName,
    required this.phone,
    required this.skill,
    required this.assignedZone,
    required this.status,
  });

  final String fullName;
  final String phone;
  final ReliefCategory skill;
  final String assignedZone;
  final VolunteerStatus status;
}

class AddVolunteerSheet extends StatefulWidget {
  const AddVolunteerSheet({super.key});

  static Future<NewVolunteerInput?> show(BuildContext context) {
    return showModalBottomSheet<NewVolunteerInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddVolunteerSheet(),
    );
  }

  @override
  State<AddVolunteerSheet> createState() => _AddVolunteerSheetState();
}

class _AddVolunteerSheetState extends State<AddVolunteerSheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _zoneController = TextEditingController();

  ReliefCategory _skill = ReliefCategory.medical;
  VolunteerStatus _status = VolunteerStatus.available;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _zoneController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final zone = _zoneController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorText = 'Enter volunteer full name.');
      return;
    }
    if (phone.isEmpty) {
      setState(() => _errorText = 'Enter contact phone number.');
      return;
    }
    if (zone.isEmpty) {
      setState(() => _errorText = 'Enter assigned relief zone.');
      return;
    }

    Navigator.of(context).pop(
      NewVolunteerInput(
        fullName: name,
        phone: phone,
        skill: _skill,
        assignedZone: zone,
        status: _status,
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
            Text('Add volunteer', style: theme.textTheme.titleLarge),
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
              label: 'Full name',
              hintText: 'e.g. Rohan Mehta',
              controller: _nameController,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Phone',
              hintText: '+91 98000 00000',
              controller: _phoneController,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Assigned zone',
              hintText: 'Camp, ward, or depot',
              controller: _zoneController,
              prefixIcon: Icons.location_on_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Primary skill', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: ReliefCategory.values.map((skill) {
                return ChoiceChip(
                  label: Text(skill.label),
                  selected: _skill == skill,
                  onSelected: (_) => setState(() => _skill = skill),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Availability', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<VolunteerStatus>(
              segments: const [
                ButtonSegment(
                  value: VolunteerStatus.available,
                  label: Text('Available'),
                ),
                ButtonSegment(
                  value: VolunteerStatus.assigned,
                  label: Text('Assigned'),
                ),
                ButtonSegment(
                  value: VolunteerStatus.offline,
                  label: Text('Offline'),
                ),
              ],
              selected: {_status},
              onSelectionChanged: (selection) {
                setState(() => _status = selection.first);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Save volunteer',
              icon: Icons.person_add_alt_1_outlined,
              fullWidth: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
