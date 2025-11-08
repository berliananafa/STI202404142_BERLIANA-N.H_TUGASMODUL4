import 'package:flutter/material.dart';
import 'app_database.dart';
import 'task_entity.dart';

class TaskFloorPage extends StatefulWidget {
  const TaskFloorPage({super.key});

  @override
  State<TaskFloorPage> createState() => _TaskFloorPageState();
}

class _TaskFloorPageState extends State<TaskFloorPage> {
  late final Future<AppDatabase> _dbFuture;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  String _searchQuery = '';
  int _currentPage = 0;
  final int _pageSize = 5;

  @override
  void initState() {
    super.initState();
    _dbFuture = $FloorAppDatabase.databaseBuilder('app_floor.db').build();
  }

  Future<void> _add() async {
    final db = await _dbFuture;
    await db.taskDao.insertTask(
      Task(title: _titleCtrl.text, description: _descCtrl.text),
    );
    _titleCtrl.clear();
    _descCtrl.clear();
  }

  Future<void> _toggle(Task t) async {
    final db = await _dbFuture;
    await db.taskDao.updateTask(
      Task(
        id: t.id,
        title: t.title,
        description: t.description,
        isCompleted: !t.isCompleted,
      ),
    );
  }

  Future<void> _delete(Task t) async {
    final db = await _dbFuture;
    await db.taskDao.deleteTask(t);
  }

  void _search(String value) {
    setState(() {
      _searchQuery = value;
      _currentPage = 0;
    });
  }

  void _nextPage(int maxCount) {
    if ((_currentPage + 1) * _pageSize < maxCount) {
      setState(() => _currentPage++);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDatabase>(
      future: _dbFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final db = snapshot.data!;

        return Scaffold(
          appBar: AppBar(title: const Text('Task (Floor) — Search & Paging')),
          body: Column(
            children: [
              // 🔍 SEARCH
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    labelText: 'Cari task...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        _search('');
                      },
                      icon: const Icon(Icons.clear),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: _search,
                ),
              ),

              // ➕ ADD TASK FORM
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    TextField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: 'Judul'),
                    ),
                    TextField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(labelText: 'Deskripsi'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _add,
                      child: const Text('Tambah'),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // ✅ STREAM LIST WITH PAGING
              Expanded(
                child: StreamBuilder<List<Task>>(
                  stream: db.taskDao.findAll(), // pakai STREAM
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // FILTER BERDASARKAN SEARCH
                    final filtered = snapshot.data!
                        .where(
                          (task) => task.title.toLowerCase().contains(
                            _searchQuery.toLowerCase(),
                          ),
                        )
                        .toList();

                    // PAGING
                    final total = filtered.length;
                    final start = _currentPage * _pageSize;
                    final end = (start + _pageSize > total)
                        ? total
                        : start + _pageSize;
                    final pageItems = (start < total)
                        ? filtered.sublist(start, end)
                        : [];

                    if (filtered.isEmpty) {
                      return const Center(child: Text("Tidak ada task"));
                    }

                    return Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            itemCount: pageItems.length,
                            itemBuilder: (_, i) {
                              final t = pageItems[i];
                              return ListTile(
                                title: Text(t.title),
                                subtitle: Text(t.description ?? ''),
                                leading: IconButton(
                                  icon: Icon(
                                    t.isCompleted
                                        ? Icons.check_box
                                        : Icons.check_box_outline_blank,
                                  ),
                                  onPressed: () => _toggle(t),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _delete(t),
                                ),
                              );
                            },
                          ),
                        ),

                        // PAGING BUTTONS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: _prevPage,
                              child: const Text("Sebelumnya"),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () => _nextPage(total),
                              child: const Text("Selanjutnya"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
