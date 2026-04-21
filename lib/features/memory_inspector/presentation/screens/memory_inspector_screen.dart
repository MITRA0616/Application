import 'package:flutter/material.dart';
import 'package:mitra/features/chat/data/memory/memory_manager.dart';

class MemoryInspectorScreen extends StatefulWidget {
  const MemoryInspectorScreen({super.key});

  @override
  State<MemoryInspectorScreen> createState() => _MemoryInspectorScreenState();
}

class _MemoryInspectorScreenState extends State<MemoryInspectorScreen> {
  final MemoryManager _memoryManager = MemoryManager();
  List<Map<String, dynamic>> _memories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final data = await _memoryManager.getAllMemories();
    setState(() {
      _memories = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteMemory(int id) async {
    await _memoryManager.deleteMemory(id);
    await _loadMemories();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Memory deleted")));
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'identity':
        return Colors.blueAccent;
      case 'preference':
        return Colors.purpleAccent;
      case 'goal':
        return Colors.orangeAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("🧠 Brain Inspector"),
        backgroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _memories.isEmpty
          ? const Center(
              child: Text(
                "No memories found",
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _memories.length,
              itemBuilder: (context, index) {
                final memory = _memories[index];
                return Card(
                  color: Colors.grey[900],
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getTypeColor(memory['type'] ?? ''),
                      child: Text(
                        (memory['importance'] ?? 0).toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      memory['content'] ?? '',
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Type: ${memory['type']}",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          "Created: ${memory['created_time']?.substring(0, 16).replaceFirst('T', ' ')}",
                          style: TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                        if (memory['last_accessed'] != null)
                          Text(
                            "Last Used: ${memory['last_accessed']?.substring(0, 16).replaceFirst('T', ' ')}",
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _deleteMemory(memory['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
