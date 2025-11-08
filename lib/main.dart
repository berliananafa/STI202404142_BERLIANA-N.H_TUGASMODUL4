import 'package:flutter/material.dart';
import 'prefs_demo.dart';
import 'file_demo.dart';
import 'task_sqflite_page.dart';
import 'task_floor_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DataPlaygroundApp());
}

class DataPlaygroundApp extends StatelessWidget {
  const DataPlaygroundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Data Playground',
      theme: ThemeData(useMaterial3: true),
      home: const HomeTabs(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Playground'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Prefs', icon: Icon(Icons.settings)),
            Tab(text: 'File', icon: Icon(Icons.save)),
            Tab(text: 'sqflite', icon: Icon(Icons.storage)),
            Tab(text: 'Floor', icon: Icon(Icons.layers)),
            Tab(text: 'API', icon: Icon(Icons.cloud)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          PrefsDemoPage(),
          FileDemoPage(),
          TaskSqflitePage(),
          TaskFloorPage(),
          Placeholder(), // ganti dengan halaman API nanti
        ],
      ),
    );
  }
}
