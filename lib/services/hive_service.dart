import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class HiveService {
  static const String _boxName = 'tasks';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskAdapter());
    await Hive.openBox<Task>(_boxName);
  }

  static Box<Task> getBox() => Hive.box<Task>(_boxName);

  // CREATE
  static Future<void> addTask(Task task) async {
    final box = getBox();
    await box.put(task.id, task);
  }

  // READ
  static List<Task> getAllTasks() {
    return getBox().values.toList();
  }

  // UPDATE
  static Future<void> updateTask(Task task) async {
    await task.save();
  }

  // DELETE
  static Future<void> deleteTask(String id) async {
    await getBox().delete(id);
  }
}