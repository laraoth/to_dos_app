import 'package:flutter/material.dart';
import '../../domain/entities/todo.dart';

class TodoItemWidget extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final void Function(String title, String description) onEdit;

  const TodoItemWidget({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  void _showEditDialog(BuildContext ctx) {
    final titleCtrl = TextEditingController(text: todo.title);
    final descCtrl = TextEditingController(text: todo.description);
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Edit Todo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final t = titleCtrl.text.trim();
              final d = descCtrl.text.trim();
              if (t.isNotEmpty) {
                onEdit(t, d);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: ListTile(
        onTap: onToggle,
        leading: Checkbox(value: todo.isDone, onChanged: (_) => onToggle()),
        title: Text(
          todo.title,
          style: TextStyle(decoration: todo.isDone ? TextDecoration.lineThrough : null),
        ),
        subtitle: todo.description.isNotEmpty ? Text(todo.description) : null,
        trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => _showEditDialog(context)),
      ),
    );
  }
}
