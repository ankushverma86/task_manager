import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onDelete;

  const TaskTile({super.key, required this.task, required this.onDelete});

  Color _getTagColor(String tag) {
    switch (tag.toLowerCase()) {
      case 'personal':
        return Colors.orange;
      case 'work':
        return Colors.deepOrange;
      case 'study':
        return Colors.blueAccent;
      case 'cf':
        return Colors.blue;
      case 'home':
        return Colors.green;
      case 'app':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      title: Text(task.title),
      subtitle: Text('${task.date.day}/${task.date.month}/${task.date.year}'),
      trailing: Wrap(
        spacing: 6,
        children: [
          ...task.tags.map((tag) => _buildTag(tag, _getTagColor(tag))),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
