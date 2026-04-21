import 'package:mitra/core/database/database_helper.dart';
import 'package:flutter/foundation.dart';

class MemoryManager {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Keyword rules for simple memory extraction
  final Map<String, int> _importanceRules = {
    'my name is': 9,
    'i prefer': 7,
    'i like': 6,
    'my goal is': 8,
    'i am building': 8,
    'remind me': 7,
  };

  Future<void> processMessage(String message) async {
    final lowerMessage = message.toLowerCase();

    // Check against rules
    for (var keyword in _importanceRules.keys) {
      if (lowerMessage.contains(keyword)) {
        await _saveMemory(message, keyword);
        // We can break after first match or collect all.
        // For simplicity, let's take the first significant match.
        return;
      }
    }
  }

  Future<void> _saveMemory(String rawContent, String triggeredKeyword) async {
    final importance = _importanceRules[triggeredKeyword] ?? 5;

    // Determine type
    String type = 'fact';
    if (triggeredKeyword.contains('prefer') ||
        triggeredKeyword.contains('like')) {
      type = 'preference';
    } else if (triggeredKeyword.contains('goal') ||
        triggeredKeyword.contains('building')) {
      type = 'goal';
    } else if (triggeredKeyword.contains('name')) {
      type = 'identity';
    }

    // 1. Summarize
    final summarizedContent = _summarize(rawContent, triggeredKeyword);

    // 2. Check for duplicates
    if (await _isDuplicate(summarizedContent)) {
      debugPrint('🙈 Memory Ignored (Duplicate): "$summarizedContent"');
      return;
    }

    final db = await _dbHelper.database;
    await db.insert('Memory', {
      'type': type,
      'content': summarizedContent,
      'importance': importance,
      'created_time': DateTime.now().toIso8601String(),
    });

    debugPrint('🧠 Memory Saved: [$type] "$summarizedContent" (Imp: $importance)');
  }

  // Simple rule-based summarization
  String _summarize(String text, String keyword) {
    String cleanText = text;
    // Basic substitution to make it third-person
    if (keyword == 'my name is') {
      cleanText = text.replaceAll(RegExp(r'my name is', caseSensitive: false), "User's name is");
    } else if (keyword == 'i prefer') {
      cleanText = text.replaceAll(RegExp(r'i prefer', caseSensitive: false), "User prefers");
    } else if (keyword == 'i like') {
      cleanText = text.replaceAll(RegExp(r'i like', caseSensitive: false), "User likes");
    } else if (keyword == 'my goal is') {
      cleanText = text.replaceAll(RegExp(r'my goal is', caseSensitive: false), "User's goal is");
    } else if (keyword == 'i am building') {
      cleanText = text.replaceAll(
        RegExp(r'i am building', caseSensitive: false),
        "User is building",
      );
    }
    return cleanText.trim();
  }

  // Check if this exact memory already exists (Normalized)
  Future<bool> _isDuplicate(String content) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Memory',
      columns: ['content'],
    );
    // basic normalization: lower case, trimmed
    final normalizedNew = content.trim().toLowerCase();

    for (var m in maps) {
      final existing = (m['content'] as String).trim().toLowerCase();
      if (existing == normalizedNew) return true;
    }
    return false;
  }

  // Retrieve relevant memories (Simple: get all high importance or recent)
  // For Part 5, we will need this.
  Future<List<String>> getRelevantMemories() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Memory',
      orderBy: 'importance DESC, created_time DESC',
      limit: 3, // Limit to top 3 for now
    );

    // Access Bump: Update last_accessed for these memories
    for (var memory in maps) {
      _updateMemoryAccess(memory['id'] as int, memory['importance'] as int);
    }

    return maps.map((e) => e['content'] as String).toList();
  }

  Future<void> _updateMemoryAccess(int id, int currentImp) async {
    final db = await _dbHelper.database;
    int newImp = currentImp;
    if (newImp < 20) {
      // Cap importance at 20
      newImp++;
    }

    await db.update(
      'Memory',
      {'last_accessed': DateTime.now().toIso8601String(), 'importance': newImp},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Part 6: Forgetting (Cleanup)
  Future<void> cleanupOldMemories() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final thirtyDaysAgo = now
        .subtract(const Duration(days: 30))
        .toIso8601String();

    // Delete if importance < 4 AND created before 30 days ago
    await db.delete(
      'Memory',
      where: 'importance < ? AND created_time < ?',
      whereArgs: [4, thirtyDaysAgo],
    );
    debugPrint("🧹 Cleanup: Deleted old/unimportant memories.");
  }

  // Part 7: Privacy (Clear all)
  Future<void> clearAllMemories() async {
    final db = await _dbHelper.database;
    await db.delete('Memory');
    debugPrint("🗑️ All memories cleared.");
  }

  // Developer Tool: Get full memory list
  Future<List<Map<String, dynamic>>> getAllMemories() async {
    final db = await _dbHelper.database;
    return await db.query('Memory', orderBy: 'created_time DESC');
  }

  // Developer Tool: Delete specific memory
  Future<void> deleteMemory(int id) async {
    final db = await _dbHelper.database;
    await db.delete('Memory', where: 'id = ?', whereArgs: [id]);
    debugPrint("🗑️ Deleted memory ID: $id");
  }
}
