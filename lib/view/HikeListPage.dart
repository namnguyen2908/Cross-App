import 'package:flutter/material.dart';
import '../model/Hike.dart' as model;
import '../database/DatabaseHelper.dart';
import '../view/HikeForm.dart';

class HikeListPage extends StatefulWidget {
  const HikeListPage({Key? key}) : super(key: key);

  @override
  State<HikeListPage> createState() => _HikeListPageState();
}

class _HikeListPageState extends State<HikeListPage> {
  final dbHelper = DatabaseHelper.instance;
  List<model.Hike> hikes = [];

  @override
  void initState() {
    super.initState();
    _loadHikes();
  }

  Future<void> _loadHikes() async {
    final allHikes = await dbHelper.getAllHikes();
    setState(() {
      hikes = allHikes;
    });
  }

  Future<void> _deleteHike(int hikeId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this hike?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await dbHelper.deleteHike(hikeId);
      _loadHikes();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hike deleted successfully')),
      );
    }
  }

  Future<void> _deleteAllHikes() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete All'),
        content: const Text('Are you sure you want to delete ALL hikes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await dbHelper.deleteAllHikes();
      _loadHikes();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All hikes deleted successfully')),
      );
    }
  }


  void _openForm({model.Hike? hike}) {
    showDialog(
      context: context,
      builder: (_) => HikeForm(
        hike: hike,
        onSubmit: () => _loadHikes(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hikes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Delete All Hikes',
            onPressed: _deleteAllHikes,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: hikes.length,
        itemBuilder: (context, index) {
          final hike = hikes[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: ListTile(
              title: Text(hike.name),
              subtitle: Text(
                  '${hike.location} - ${hike.date.toLocal().toIso8601String().split("T")[0]}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _openForm(hike: hike),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteHike(hike.hikeId!),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}