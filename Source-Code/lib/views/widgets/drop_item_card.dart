import 'package:dropora/data/models/drop_item.dart';
import 'package:material_ui/material_ui.dart';

class DropItemCard extends StatelessWidget {
  const DropItemCard({
    super.key,
    required this.item,
    required this.onToggle,
  });

  final DropItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          item.isCompleted
              ? Icons.check_circle
              : Icons.radio_button_unchecked,
        ),
        title: Text(
          item.title,
          style: item.isCompleted
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: item.description.isNotEmpty ? Text(item.description) : null,
        onTap: onToggle,
      ),
    );
  }
}
