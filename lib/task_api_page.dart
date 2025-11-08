import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'task_api_model.dart';
import 'task_api_service.dart';

class TaskApiPage extends StatefulWidget {
  const TaskApiPage({super.key});

  @override
  State<TaskApiPage> createState() => _TaskApiPageState();
}

class _TaskApiPageState extends State<TaskApiPage> {
  late final TaskApiService api;
  final Dio _dio = Dio();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  List<TaskDto> _tasks = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    api = TaskApiService(_dio);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _loading = true);
    try {
      _tasks = await _withRetry(() => api.getTasks());
    } catch (e) {
      _showError('Gagal memuat data: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addTask() async {
    if (_titleCtrl.text.isEmpty) return;
    final newTask = TaskDto(
      id: null,
      title: _titleCtrl.text,
      description: _descCtrl.text,
      isCompleted: false,
    );

    try {
      await _withRetry(() => api.createTask(newTask));
      _titleCtrl.clear();
      _descCtrl.clear();
      _loadTasks();
    } catch (e) {
      _showError('Gagal menambah tugas: $e');
    }
  }

  Future<void> _updateTask(TaskDto task) async {
    try {
      final updated = TaskDto(
        id: task.id,
        title: task.title,
        description: task.description,
        isCompleted: task.isCompleted,
      );

      await _withRetry(() => api.updateTask(task.id ?? 0, updated));
      _loadTasks();
    } catch (e) {
      _showError('Gagal memperbarui tugas: $e');
    }
  }

  Future<void> _deleteTask(TaskDto task) async {
    try {
      await _withRetry(() => api.deleteTask(task.id ?? 0));
      _loadTasks();
    } catch (e) {
      _showError('Gagal menghapus tugas: $e');
    }
  }

  /// Helper retry logic untuk penanganan timeout / network error
  Future<T> _withRetry<T>(Future<T> Function() fn) async {
    const int maxRetries = 3;
    int attempt = 0;
    while (true) {
      try {
        return await fn().timeout(const Duration(seconds: 5));
      } on TimeoutException catch (_) {
        attempt++;
        if (attempt >= maxRetries) rethrow;
        await Future.delayed(const Duration(seconds: 1));
      } on DioException catch (e) {
        attempt++;
        if (attempt >= maxRetries) rethrow;
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.receiveTimeout) {
          await Future.delayed(const Duration(seconds: 1));
        } else {
          rethrow;
        }
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task API Demo'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTasks),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTasks,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Judul'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _addTask,
                    child: const Text('Tambah'),
                  ),
                  const Divider(),
                  ..._tasks.map(
                    (t) => Card(
                      child: ListTile(
                        title: Text(t.title),
                        subtitle: Text(t.description ?? ''),
                        leading: Checkbox(
                          value: t.isCompleted,
                          onChanged: (v) {
                            final updated = TaskDto(
                              id: t.id,
                              title: t.title,
                              description: t.description,
                              isCompleted: v ?? false,
                            );
                            _updateTask(updated);
                          },
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteTask(t),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
