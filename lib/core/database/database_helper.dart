import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _dbName = 'quran_index.db';
  static const _dbVersion = 2;

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  // ─── Init: copy DB dari assets → local storage ────────────────────────────
  Future<void> initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    final exists = await databaseExists(path);
    if (!exists) {
      await Directory(dirname(path)).create(recursive: true);
      final data = await rootBundle.load('assets/db/quran_index.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(path).writeAsBytes(bytes, flush: true);
    }
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, v) async => await _createBookmarkTable(db),
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) await _createBookmarkTable(db);
      },
    );
  }

  Future<void> _createBookmarkTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmark (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        surat     INTEGER NOT NULL,
        ayat      INTEGER NOT NULL,
        saved_at  INTEGER NOT NULL,
        UNIQUE(surat, ayat)
      )
    ''');
  }

  // ─── KATEGORI ─────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAllKategori() async {
    final db = await database;
    return db.rawQuery('''
      SELECT k.id, k.nama, COUNT(DISTINCT t.id) AS jumlah_topik
      FROM kategori k LEFT JOIN topik t ON t.kategori_id = k.id
      GROUP BY k.id ORDER BY k.id
    ''');
  }

  // ─── TOPIK ────────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getTopikByKategori(int kategoriId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT t.id, t.nama, t.level, t.parent_id,
        COUNT(ta.id) AS jumlah_ayat,
        (SELECT COUNT(*) FROM topik WHERE parent_id = t.id) AS jumlah_sub
      FROM topik t LEFT JOIN topik_ayat ta ON ta.topik_id = t.id
      WHERE t.kategori_id = ? AND t.parent_id IS NULL
      GROUP BY t.id ORDER BY t.id
    ''', [kategoriId]);
  }

  Future<List<Map<String, dynamic>>> getSubTopik(int parentId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT t.id, t.nama, t.level, t.parent_id,
        COUNT(ta.id) AS jumlah_ayat,
        (SELECT COUNT(*) FROM topik WHERE parent_id = t.id) AS jumlah_sub
      FROM topik t LEFT JOIN topik_ayat ta ON ta.topik_id = t.id
      WHERE t.parent_id = ?
      GROUP BY t.id ORDER BY t.id
    ''', [parentId]);
  }

  // ─── AYAT ─────────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAyatByTopik(int topikId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT ta.surat, ta.ayat, a.teks, a.teks_arab, a.nama_surat, a.nama_surat_latin
      FROM topik_ayat ta
      LEFT JOIN ayat a ON a.surat = ta.surat AND a.ayat = ta.ayat
      WHERE ta.topik_id = ? ORDER BY ta.surat, ta.ayat
    ''', [topikId]);
  }

  Future<Map<String, dynamic>?> getAyatDetail(int surat, int ayat) async {
    final db = await database;
    final r = await db.rawQuery('''
      SELECT surat, ayat, teks, teks_arab, nama_surat, nama_surat_latin
      FROM ayat WHERE surat = ? AND ayat = ?
    ''', [surat, ayat]);
    return r.isNotEmpty ? r.first : null;
  }

  // ─── SEARCH ───────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> searchTopik(String query) async {
    final db = await database;
    return db.rawQuery('''
      SELECT t.id, t.nama, t.kategori_id, k.nama AS nama_kategori, COUNT(ta.id) AS jumlah_ayat
      FROM topik t JOIN kategori k ON k.id = t.kategori_id
      LEFT JOIN topik_ayat ta ON ta.topik_id = t.id
      WHERE LOWER(t.nama) LIKE LOWER(?) GROUP BY t.id ORDER BY t.id LIMIT 50
    ''', ['%$query%']);
  }

  Future<List<Map<String, dynamic>>> searchAyat(String query) async {
    final db = await database;
    return db.rawQuery('''
      SELECT surat, ayat, teks, teks_arab, nama_surat_latin
      FROM ayat WHERE LOWER(teks) LIKE LOWER(?)
      ORDER BY surat, ayat LIMIT 50
    ''', ['%$query%']);
  }

  // ─── BOOKMARK ─────────────────────────────────────────────────────────────
  Future<bool> isBookmarked(int surat, int ayat) async {
    final db = await database;
    final r = await db.rawQuery(
      'SELECT id FROM bookmark WHERE surat=? AND ayat=?', [surat, ayat]);
    return r.isNotEmpty;
  }

  Future<bool> toggleBookmark(int surat, int ayat) async {
    final db = await database;
    final exists = await isBookmarked(surat, ayat);
    if (exists) {
      await db.delete('bookmark', where: 'surat=? AND ayat=?', whereArgs: [surat, ayat]);
      return false;
    } else {
      await db.insert('bookmark', {
        'surat': surat,
        'ayat': ayat,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    }
  }

  Future<List<Map<String, dynamic>>> getAllBookmarks() async {
    final db = await database;
    return db.rawQuery('''
      SELECT b.surat, b.ayat, b.saved_at,
        a.teks, a.teks_arab, a.nama_surat, a.nama_surat_latin
      FROM bookmark b
      LEFT JOIN ayat a ON a.surat = b.surat AND a.ayat = b.ayat
      ORDER BY b.saved_at DESC
    ''');
  }

  Future<void> removeBookmark(int surat, int ayat) async {
    final db = await database;
    await db.delete('bookmark', where: 'surat=? AND ayat=?', whereArgs: [surat, ayat]);
  }

  // ─── AYAT OF THE DAY ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> getRandomAyat() async {
    final db = await database;
    final count = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM topik_ayat ta JOIN ayat a ON a.surat=ta.surat AND a.ayat=ta.ayat WHERE a.teks_arab IS NOT NULL');
    final total = count.first['c'] as int;
    final offset = DateTime.now().millisecondsSinceEpoch % total;
    final r = await db.rawQuery('''
      SELECT a.surat, a.ayat, a.teks_arab, a.teks, a.nama_surat, a.nama_surat_latin
      FROM topik_ayat ta JOIN ayat a ON a.surat=ta.surat AND a.ayat=ta.ayat
      WHERE a.teks_arab IS NOT NULL LIMIT 1 OFFSET ?
    ''', [offset]);
    return r.isNotEmpty ? r.first : null;
  }

  // ─── STATS ────────────────────────────────────────────────────────────────
  Future<Map<String, int>> getStats() async {
    final db = await database;
    final k = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM kategori')) ?? 0;
    final t = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM topik')) ?? 0;
    final a = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ayat')) ?? 0;
    final b = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM bookmark')) ?? 0;
    return {'kategori': k, 'topik': t, 'ayat': a, 'bookmark': b};
  }
}
