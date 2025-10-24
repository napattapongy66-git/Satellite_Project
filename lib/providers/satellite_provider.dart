import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/satellite_model.dart';

class SatelliteProvider with ChangeNotifier {
  late Database _db;
  bool _ready = false;
  List<Satellite> _items = [];

  bool get ready => _ready;
  List<Satellite> get items => List.unmodifiable(_items);

  Future<void> bootstrap() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'satellite_app.db'),
      version: 2,
      onCreate: (db, v) async {
        await _createSchema(db);
      },
      onUpgrade: (db, oldV, newV) async {
        await db.execute('DROP TABLE IF EXISTS satellites');
        await _createSchema(db);
      },
    );
    _ready = true;
    await seedIfEmpty();
    await fetchAll();
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('CREATE TABLE satellites(id TEXT PRIMARY KEY, name TEXT, noradId TEXT, operatorName TEXT, orbitType TEXT, status TEXT, launchDate TEXT, description TEXT, imageUrl TEXT)');
  }

  Future<void> seedIfEmpty() async {
    final c = Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM satellites')) ?? 0;
    if (c > 0) return;
    final now = DateTime.now();
    final preset = [
      Satellite(id: _genId(), name: 'Aquila-1', noradId: '99001', operatorName: 'NovaSpace', orbitType: 'LEO', status: 'Active', launchDate: now.subtract(const Duration(days: 850)), description: 'Earth observation with hyperspectral camera', imageUrl: ''),
      Satellite(id: _genId(), name: 'Helios-X', noradId: '99002', operatorName: 'Solaris', orbitType: 'GEO', status: 'Active', launchDate: now.subtract(const Duration(days: 1600)), description: 'Weather and solar flux monitor', imageUrl: ''),
      Satellite(id: _genId(), name: 'Poseidon', noradId: '99003', operatorName: 'BlueOcean', orbitType: 'MEO', status: 'Standby', launchDate: now.subtract(const Duration(days: 430)), description: 'Maritime AIS and SAR payload', imageUrl: ''),
      Satellite(id: _genId(), name: 'Nyx-3', noradId: '99004', operatorName: 'Lunaris', orbitType: 'HEO', status: 'Deorbited', launchDate: now.subtract(const Duration(days: 2200)), description: 'Deep space comms demonstrator', imageUrl: ''),
    ];
    for (final s in preset) {
      await _db.insert('satellites', s.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> fetchAll() async {
    final rows = await _db.query('satellites', orderBy: 'launchDate DESC');
    _items = rows.map((e) => Satellite.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> add(Satellite s) async {
    await _db.insert('satellites', s.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
    _items.insert(0, s);
    notifyListeners();
  }

  Future<void> update(Satellite s) async {
    await _db.update('satellites', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
    final i = _items.indexWhere((e) => e.id == s.id);
    if (i != -1) _items[i] = s;
    notifyListeners();
  }

  Future<bool> remove(String id) async {
    final n = await _db.delete('satellites', where: 'id = ?', whereArgs: [id]);
    if (n > 0) {
      _items.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Map<String, int> statusCount() {
    final map = <String, int>{};
    for (final s in _items) {
      map[s.status] = (map[s.status] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> orbitCount() {
    final map = <String, int>{};
    for (final s in _items) {
      map[s.orbitType] = (map[s.orbitType] ?? 0) + 1;
    }
    return map;
  }

  String _genId() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
  }
}
