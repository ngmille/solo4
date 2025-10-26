// lib/main.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> _tasks = [];
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
  final prefs = await SharedPreferences.getInstance();
  final String? tasksJson = prefs.getString('tasks');

  if (tasksJson != null) {
    try {
      final decodedList = jsonDecode(tasksJson) as List<dynamic>;
      setState(() {
        _tasks..clear()..addAll(decodedList.cast<Map<String, dynamic>>());
      });
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      await _clearTasks(silent: true);
    }
  }

  // No tasks but no errors
  if (mounted) {
    setState(() => _isLoading = false);
  }
}

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String tasksJson = jsonEncode(_tasks);
    await prefs.setString('tasks', tasksJson);
  }

  void _addTask() {
    if (_controller.text.trim().isNotEmpty) {
      final newTask = {
        'title': _controller.text.trim(),
        'done': false,
      };
      setState(() {
        _tasks.add(newTask);
      });
      _controller.clear();
      _saveTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task added'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _done(int index) {
    // Make sure the index is valid in the task list
    if (index >= 0 && index < _tasks.length) {
      setState(() {
        _tasks[index]['done'] = !_tasks[index]['done'];
      });
      _saveTasks();
    }
  }

  Future<void> _deleteTask(int index) async {
    if (index >= 0 && index < _tasks.length) {
      setState(() {
        _tasks.removeAt(index);
      });
      await _saveTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

Future<void> _clearTasks({bool silent = false}) async {
  setState(() => _tasks.clear());
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('tasks');

  // Don't print message if there is an error
  if (!silent) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All tasks cleared.'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('To-Do List'),
        elevation: 3,
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            tooltip: 'Clear all tasks',
            onPressed: _tasks.isEmpty ? null : _clearTasks,
          ),
        ],
      ),
      body: _isLoading
        // Input field and add button
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            labelText: 'Enter a new task',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _addTask(),
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addTask,
                        style: ElevatedButton.styleFrom(
                          shape: CircleBorder(),
                          padding: const EdgeInsets.all(15)
                        ),
                        child: Icon(Icons.add, size: 33),
                      ),
                    ],
                  ),
                ),
                // Task list
                Expanded(
                  child: _tasks.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'No tasks yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            final task = _tasks[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: Checkbox(
                                  value: task['done'] as bool,
                                  onChanged: (_) => _done(index),
                                ),
                                title: Text(
                                  task['title'],
                                  style: TextStyle(
                                    decoration: (task['done'] as bool)
                                        ? TextDecoration.lineThrough
                                        : null,
                                    fontSize: 16,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteTask(index),
                                  tooltip: 'Delete task',
                                ),
                              ),
                            );
                          },
                        ),
                  ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}