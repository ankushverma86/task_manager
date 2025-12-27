import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import 'add_task_screen.dart';
import 'calendar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  Widget _buildHeader() {
    final now = DateTime.now();
    final formattedDate = "${now.day} ${_monthName(now.month)}";

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF9DCEFF), Color(0xFF92A3FD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.grid_view_rounded, color: Colors.white),
              Icon(Icons.more_horiz, color: Colors.white),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "Today, $formattedDate",
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Text(
            "My Tasks",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search tasks...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6, top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildTask(BuildContext context, Task task, VoidCallback onDelete) {
    final tagWidgets = task.tags.map((tag) {
      final color = _getTagColor(tag);
      return _buildTag(tag, color);
    }).toList();

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Text(
          '${task.date.day}/${task.date.month}/${task.date.year}',
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Wrap(spacing: 6, children: tagWidgets),
        onLongPress: () => _showDeleteDialog(context, onDelete),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, VoidCallback onDelete) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Task"),
        content: const Text("Are you sure you want to delete this task?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              onDelete();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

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

  List<Task> _filterByDate(List<Task> tasks, DateTime Function() criteria) {
    return tasks.where((t) {
      final target = criteria();
      return t.date.year == target.year &&
          t.date.month == target.month &&
          t.date.day == target.day;
    }).toList();
  }

  List<Task> _filterThisWeek(List<Task> tasks) {
    final now = DateTime.now();
    final endOfWeek = now.add(const Duration(days: 7));
    return tasks.where((t) => t.date.isAfter(now) && t.date.isBefore(endOfWeek)).toList();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final tasks = taskProvider.tasks;

    final filteredTasks = tasks.where((task) {
      return task.title.toLowerCase().contains(searchQuery);
    }).toList();

    final todayTasks = _filterByDate(filteredTasks, () => DateTime.now());
    final tomorrowTasks = _filterByDate(filteredTasks, () => DateTime.now().add(const Duration(days: 1)));
    final thisWeekTasks = _filterThisWeek(filteredTasks);

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: filteredTasks.isEmpty
                ? const Center(child: Text("No tasks found."))
                : ListView(
                    children: [
                      if (todayTasks.isNotEmpty) ...[
                        _buildSectionTitle('Today'),
                        ...todayTasks.map(
                          (task) => _buildTask(context, task, () => taskProvider.removeTask(task.id)),
                        ),
                      ],
                      if (tomorrowTasks.isNotEmpty) ...[
                        _buildSectionTitle('Tomorrow'),
                        ...tomorrowTasks.map(
                          (task) => _buildTask(context, task, () => taskProvider.removeTask(task.id)),
                        ),
                      ],
                      if (thisWeekTasks.isNotEmpty) ...[
                        _buildSectionTitle('This Week'),
                        ...thisWeekTasks.map(
                          (task) => _buildTask(context, task, () => taskProvider.removeTask(task.id)),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CalendarScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle, size: 30), label: 'Add Task'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
        ],
      ),
    );
  } 
}
