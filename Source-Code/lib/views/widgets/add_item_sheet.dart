import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class NewItemInput {
  const NewItemInput({
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
  });

  final String title;
  final String description;
  final String category;
  final ItemPriority priority;
}

/// Modal bottom sheet for creating a workspace item on the Home dashboard.
class AddItemSheet extends StatefulWidget {
  const AddItemSheet({super.key});

  static Future<NewItemInput?> show(BuildContext context) {
    return showModalBottomSheet<NewItemInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddItemSheet(),
    );
  }

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  static const List<String> _categories = [
    'General',
    'Design',
    'Development',
    'Planning',
  ];

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'General';
  ItemPriority _selectedPriority = ItemPriority.medium;
  String? _titleError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Enter a title for this item.');
      return;
    }
    Navigator.of(context).pop(
      NewItemInput(
        title: title,
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        priority: _selectedPriority,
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
            Text('New workspace item', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Title',
              hintText: 'e.g. Review onboarding copy',
              controller: _titleController,
              errorText: _titleError,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_titleError != null) {
                  setState(() => _titleError = null);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Description',
              hintText: 'Optional details...',
              controller: _descriptionController,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Category', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _categories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Priority', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ItemPriority>(
              segments: const [
                ButtonSegment(value: ItemPriority.low, label: Text('Low')),
                ButtonSegment(
                  value: ItemPriority.medium,
                  label: Text('Medium'),
                ),
                ButtonSegment(value: ItemPriority.high, label: Text('High')),
              ],
              selected: {_selectedPriority},
              onSelectionChanged: (selection) {
                setState(() => _selectedPriority = selection.first);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Create item',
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
