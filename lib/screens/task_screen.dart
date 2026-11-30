import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late Box _box;

  @override
  void initState() {
    super.initState();
    _box = Hive.box('tasks');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Planner"),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, Box box, _) {
          List tasks = box.values.toList();
          if (tasks.isEmpty) {
            return const Center(
              child: Text(
                "No tasks added yet!",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (BuildContext context, int index) {
              var task = Task.fromMap(tasks[index]);
              String formattedDate =
                  "${task.timeStamp.day}/${task.timeStamp.month}/${task.timeStamp.year} ${task.timeStamp.hour}:${task.timeStamp.minute.toString().padLeft(2, '0')}";

              return ListTile(
                title: Text(
                  task.todo,
                  style: TextStyle(
                    decoration: task.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(formattedDate),
                trailing: Icon(
                  task.done ? Icons.check_box_outlined : Icons.check_box_outline_blank,
                  color: task.done ? Colors.green : null,
                ),
                onTap: () {
                  task.done = !task.done;
                  box.putAt(index, task.toMap());
                },
                onLongPress: () {
                  box.deleteAt(index);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: displayTaskPop,
        child: const Icon(Icons.add),
      ),
    );
  }

  void displayTaskPop() {
    String? content;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Add a ToDo"),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Enter task details...",
            ),
            onChanged: (value) {
              content = value;
            },
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                var task = Task(
                  todo: value.trim(),
                  timeStamp: DateTime.now(),
                  done: false,
                );
                _box.add(task.toMap());
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (content != null && content!.trim().isNotEmpty) {
                  var task = Task(
                    todo: content!.trim(),
                    timeStamp: DateTime.now(),
                    done: false,
                  );
                  _box.add(task.toMap());
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }
}
