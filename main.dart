import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: TaskListScreen(),
  ));
}

// --- 1. МОДЕЛЬ ДАНИХ ---
class Task {
  String id;
  String title;
  String description;
  bool isCompleted;
  String createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
  });
}

// --- 2. ГОЛОВНИЙ ЕКРАН (СПИСОК) ---
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final List<Task> _tasks = [
    Task(id: '1', title: 'Зробити Практичну №3', description: 'Навігація у Flutter', createdAt: '10.03.2026', isCompleted: true),
    Task(id: '2', title: 'Завантажити звіт', description: 'Відправити PDF викладачу', createdAt: '11.03.2026', isCompleted: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мої завдання'), backgroundColor: Colors.blue[200]),
      body: ListView.builder(
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: Checkbox(
                value: task.isCompleted,
                onChanged: (val) {
                  setState(() => task.isCompleted = val!);
                },
              ),
              title: Text(task.title, style: TextStyle(decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
              subtitle: Text(task.createdAt),
              // Перехід на екран деталей
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TaskDetailScreen(task: task)),
                );
                if (result == 'delete') {
                  setState(() => _tasks.removeAt(index));
                } else if (result is Task) {
                  setState(() => _tasks[index] = result);
                }
              },
            ),
          );
        },
      ),
      // Перехід на екран створення
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newTask = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddTaskScreen()));
          if (newTask is Task) setState(() => _tasks.add(newTask));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --- 3. ЕКРАН ДОДАВАННЯ / РЕДАГУВАННЯ ---
class AddTaskScreen extends StatefulWidget {
  final Task? taskToEdit;
  const AddTaskScreen({super.key, this.taskToEdit});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.taskToEdit != null) {
      _titleController.text = widget.taskToEdit!.title;
      _descController.text = widget.taskToEdit!.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.taskToEdit == null ? 'Нове завдання' : 'Редагувати'), backgroundColor: Colors.blue[200]),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Назва', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Опис', border: OutlineInputBorder())),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: Colors.blue),
              onPressed: () {
                if (_titleController.text.isEmpty) return;
                final task = Task(
                  id: widget.taskToEdit?.id ?? DateTime.now().toString(),
                  title: _titleController.text,
                  description: _descController.text,
                  isCompleted: widget.taskToEdit?.isCompleted ?? false,
                  createdAt: widget.taskToEdit?.createdAt ?? 'Сьогодні',
                );
                Navigator.pop(context, task);
              },
              child: const Text('Зберегти', style: TextStyle(color: Colors.white, fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}

// --- 4. ЕКРАН ДЕТАЛЕЙ ---
class TaskDetailScreen extends StatelessWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Деталі'), backgroundColor: Colors.blue[200]),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(task.description, style: const TextStyle(fontSize: 18)),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final updated = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddTaskScreen(taskToEdit: task)));
                      if (updated != null) Navigator.pop(context, updated);
                    },
                    child: const Text('Редагувати'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Видалити?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ні')),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                Navigator.pop(context, 'delete');
                              }, 
                              child: const Text('Так', style: TextStyle(color: Colors.red))
                            ),
                          ],
                        )
                      );
                    },
                    child: const Text('Видалити', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}