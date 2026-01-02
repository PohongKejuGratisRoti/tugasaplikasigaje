import 'package:flutter/material.dart';
import 'db_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data = await DBHelper.getAll();
    setState(() => notes = data);
  }

  void addNote() async {
    if (_controller.text.isEmpty) return;
    await DBHelper.insert(_controller.text);
    _controller.clear();
    loadData();
  }

  void editNote(int id, String oldTitle) {
    _controller.text = oldTitle;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit'),
        content: TextField(controller: _controller),
        actions: [
          TextButton(
            onPressed: () async {
              await DBHelper.update(id, _controller.text);
              _controller.clear();
              Navigator.pop(context);
              loadData();
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  void deleteNote(int id) async {
    await DBHelper.delete(id);
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter SQFLite CRUD')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter note',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: addNote,
                )
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: notes.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(notes[i]['title']),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () =>
                          editNote(notes[i]['id'], notes[i]['title']),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => deleteNote(notes[i]['id']),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
