import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'mitra_database.db');

    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Conversation(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chat_id INTEGER DEFAULT 1,
        role TEXT,
        message TEXT,
        time TEXT
      )
    ''');
    await _createMemoryTable(db);
    await _createChatSessionTable(db);

    // Create default session for initial install
    await db.insert('ChatSession', {
      'title': 'New Chat',
      'created_time': DateTime.now().toIso8601String(),
      'last_updated_time': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createMemoryTable(db);
    }
    if (oldVersion < 3) {
      await _createChatSessionTable(db);
      // Migrate Conversation table
      try {
        await db.execute(
          'ALTER TABLE Conversation ADD COLUMN chat_id INTEGER DEFAULT 1',
        );
      } catch (e) {
        debugPrint("Error migrating Conversation table: $e");
      }

      // Ensure logic valid by creating default session 1 if not exists
      await db.insert('ChatSession', {
        'id': 1,
        'title': 'Legacy Chat', // Identify old chats
        'created_time': DateTime.now().toIso8601String(),
        'last_updated_time': DateTime.now().toIso8601String(),
      });
    }
    if (oldVersion < 4) {
      // 1. Add index for performance
      await db.execute(
        'CREATE INDEX idx_conversation_chat_id ON Conversation(chat_id)',
      );

      // 2. Add last_accessed to Memory
      try {
        await db.execute('ALTER TABLE Memory ADD COLUMN last_accessed TEXT');
      } catch (e) {
        debugPrint("Error adding last_accessed to Memory: $e");
      }
    }
  }

  Future<void> _createChatSessionTable(Database db) async {
    await db.execute('''
      CREATE TABLE ChatSession(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        created_time TEXT,
        last_updated_time TEXT
      )
    ''');
  }

  Future<void> _createMemoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE Memory(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT,
        content TEXT,
        importance INTEGER,
        created_time TEXT,
        last_accessed TEXT
      )
    ''');
  }

  // Insert a message (User or Bot)
  Future<int> insertMessage(int chatId, String role, String message) async {
    // assert(chunkId != null, "Chat ID must not be null"); // Runtime check desirable but let's just assert

    final db = await database;

    // Update last_updated_time for the session
    await db.update(
      'ChatSession',
      {'last_updated_time': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [chatId],
    );

    return await db.insert('Conversation', {
      'chat_id': chatId,
      'role': role,
      'message': message, // Storing raw message
      'time': DateTime.now().toIso8601String(),
    });
  }

  // Pruning helper (Keep last N messages)
  Future<void> pruneMessages(int chatId, {int limit = 200}) async {
    final db = await database;
    try {
      // Delete messages that are NOT in the top N recent ones
      await db.execute(
        '''
         DELETE FROM Conversation 
         WHERE chat_id = ? 
         AND id NOT IN (
           SELECT id FROM Conversation 
           WHERE chat_id = ? 
           ORDER BY time DESC 
           LIMIT ?
         )
       ''',
        [chatId, chatId, limit],
      );
    } catch (e) {
      debugPrint("Error pruning messages: $e");
    }
  }

  // Get all messages sorted by time for a SPECIFIC CHAT
  Future<List<Map<String, dynamic>>> getMessages(int chatId) async {
    final db = await database;
    return await db.query(
      'Conversation',
      where: 'chat_id = ?',
      whereArgs: [chatId],
      orderBy: 'time DESC', // Newest first (for reverse list view)
    );
  }

  // Clear chat (Delete messages for a specific chat)
  Future<void> clearChat(int chatId) async {
    final db = await database;
    await db.delete('Conversation', where: 'chat_id = ?', whereArgs: [chatId]);
  }

  // Session Management

  Future<int> createSession(String title) async {
    final db = await database;
    return await db.insert('ChatSession', {
      'title': title,
      'created_time': DateTime.now().toIso8601String(),
      'last_updated_time': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    final db = await database;
    return await db.query('ChatSession', orderBy: 'last_updated_time DESC');
  }

  Future<void> deleteSession(int chatId) async {
    final db = await database;
    await db.delete('ChatSession', where: 'id = ?', whereArgs: [chatId]);
    await db.delete('Conversation', where: 'chat_id = ?', whereArgs: [chatId]);
  }

  Future<void> updateSessionTitle(int chatId, String newTitle) async {
    final db = await database;
    await db.update(
      'ChatSession',
      {'title': newTitle},
      where: 'id = ?',
      whereArgs: [chatId],
    );
  }
}
