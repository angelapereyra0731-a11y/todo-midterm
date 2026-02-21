import 'package:flutter/cupertino.dart';
import '../models/task.dart';
import '../services/hive_service.dart';
import 'add_edit_task_screen.dart';
import 'settings_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  int _selectedSegment = 0; // 0 = All, 1 = Active, 2 = Done


  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    setState(() {
      _tasks = HiveService.getAllTasks()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  List<Task> get _filteredTasks {
    switch (_selectedSegment) {
      case 1:
        return _tasks.where((t) => !t.isCompleted).toList();
      case 2:
        return _tasks.where((t) => t.isCompleted).toList();
      default:
        return _tasks;
    }
  }

  Future<void> _toggleComplete(Task task) async {
    task.isCompleted = !task.isCompleted;
    await HiveService.updateTask(task);
    _loadTasks();
  }

  Future<void> _deleteTask(Task task) async {
    await HiveService.deleteTask(task.id);
    _loadTasks();
  }

  void _confirmDelete(Task task) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _deleteTask(task);
            },
            child: const Text('Delete'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _goToAddTask() async {
    await Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const AddEditTaskScreen()),
    );
    _loadTasks();
  }

  void _goToEditTask(Task task) async {
    await Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
    );
    _loadTasks();
  }

  void _confirmLogout() {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.of(context).pushAndRemoveUntil(
                CupertinoPageRoute(builder: (_) => const AuthScreen()),
                    (route) => false, // removes all previous routes
              );
            },
            child: const Text('Log Out'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTasks;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('My Tasks'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => const SettingsScreen()),
            );
          },
          child: const Icon(CupertinoIcons.settings),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _confirmLogout,
              child: const Icon(
                CupertinoIcons.square_arrow_right,
                color: CupertinoColors.systemRed,
              ),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _goToAddTask,
              child: const Icon(CupertinoIcons.add),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: CupertinoSegmentedControl<int>(
                children: const {
                  0: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('All'),
                  ),
                  1: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Active'),
                  ),
                  2: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Done'),
                  ),
                },
                onValueChanged: (val) {
                  setState(() => _selectedSegment = val);
                },
                groupValue: _selectedSegment,
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _selectedSegment == 2
                          ? CupertinoIcons.checkmark_circle
                          : CupertinoIcons.tray,
                      size: 60,
                      color: CupertinoColors.systemGrey3,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedSegment == 2
                          ? 'No completed tasks yet'
                          : 'No tasks here!\nTap + to add one.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: CupertinoColors.secondaryLabel,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, index) {
                  final task = filtered[index];
                  return _TaskTile(
                    task: task,
                    onToggle: () => _toggleComplete(task),
                    onEdit: () => _goToEditTask(task),
                    onDelete: () => _confirmDelete(task),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TaskTile({
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey5.withOpacity(0.5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CupertinoListTile(
        leading: GestureDetector(
          onTap: onToggle,
          child: Icon(
            task.isCompleted
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.circle,
            color: task.isCompleted
                ? CupertinoColors.systemGreen
                : CupertinoColors.systemGrey,
            size: 26,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration:
            task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted
                ? CupertinoColors.secondaryLabel
                : CupertinoColors.label,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: task.description.isNotEmpty
            ? Text(
          task.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: CupertinoColors.secondaryLabel,
          ),
        )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: onEdit,
              child: const Icon(CupertinoIcons.pencil,
                  color: CupertinoColors.systemBlue, size: 20),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: onDelete,
              child: const Icon(CupertinoIcons.trash,
                  color: CupertinoColors.systemRed, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}