import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/history_enums.dart';
import '../models/history_item.dart';
import '../models/history_session.dart';

class LocalHistoryRepository {
  static const String _dbName = 'history_v1.db';
  static const String _tableSessions = 'history_sessions';
  static const String _tableItems = 'history_items';

  static final LocalHistoryRepository instance = LocalHistoryRepository._init();
  static Database? _database;

  LocalHistoryRepository._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_dbName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableSessions (
        id TEXT PRIMARY KEY,
        operation_type TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        item_count INTEGER NOT NULL,
        success_count INTEGER NOT NULL,
        failed_count INTEGER NOT NULL,
        total_original_bytes INTEGER NOT NULL,
        total_output_bytes INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tableItems (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        source_name TEXT NOT NULL,
        source_path TEXT NOT NULL,
        output_path TEXT NOT NULL,
        original_bytes INTEGER NOT NULL,
        output_bytes INTEGER NOT NULL,
        original_width INTEGER NOT NULL,
        original_height INTEGER NOT NULL,
        output_width INTEGER NOT NULL,
        output_height INTEGER NOT NULL,
        status TEXT NOT NULL,
        error_message TEXT,
        FOREIGN KEY (session_id) REFERENCES $_tableSessions (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> saveSession(HistorySession session) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert(
        _tableSessions,
        session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final item in session.items) {
        await txn.insert(
          _tableItems,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<HistorySession>> getRecentSessions(int limit) async {
    final db = await instance.database;
    final result = await db.query(
      _tableSessions,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return result.map((json) => HistorySession.fromMap(json)).toList();
  }

  Future<List<HistorySession>> getAllSessions({
    int? limit,
    int? offset,
    HistoryOperationType? filterType,
  }) async {
    final db = await instance.database;
    final result = await db.query(
      _tableSessions,
      where: filterType != null ? 'operation_type = ?' : null,
      whereArgs: filterType != null ? [filterType.name] : null,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );
    return result.map((json) => HistorySession.fromMap(json)).toList();
  }

  Future<HistorySession?> getSessionDetails(String sessionId) async {
    final db = await instance.database;

    final sessionResult = await db.query(
      _tableSessions,
      where: 'id = ?',
      whereArgs: [sessionId],
      limit: 1,
    );

    if (sessionResult.isEmpty) return null;

    final itemsResult = await db.query(
      _tableItems,
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );

    final items = itemsResult.map((json) => HistoryItem.fromMap(json)).toList();

    return HistorySession.fromMap(sessionResult.first, items: items);
  }

  Future<void> deleteSession(String sessionId) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete(
        _tableItems,
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      await txn.delete(_tableSessions, where: 'id = ?', whereArgs: [sessionId]);
    });
  }

  Future<void> clearHistory() async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete(_tableItems);
      await txn.delete(_tableSessions);
    });
  }
}
