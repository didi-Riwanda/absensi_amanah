import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/absen.dart';

  // sqflite → library untuk SQLite di Flutter.
  // path → untuk menggabungkan path file database.
  // absen.dart → model data Absen (supaya gampang convert Map <-> Object).

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // Ini bikin class hanya punya satu instance (singleton).
  // Jadi saat kamu pakai DatabaseHelper(), yang dipakai selalu instance yang sama.
  // Tujuannya: database cuma dibuka sekali, gak banyak koneksi.

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  // Cek apakah _database sudah ada → kalau ada, langsung dipakai.
  // Kalau belum ada → panggil _initDB() untuk bikin database baru.

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'absensi.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE absen(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tanggal TEXT,
            jam TEXT,
            tipe TEXT
          )
        ''');
      },
    );
  }

  // getDatabasesPath() → ambil folder database di device.
  // join() → gabung path dengan nama file absensi.db.
  // openDatabase() → buka/buat database.
  // onCreate → jalan sekali saat database pertama kali dibuat.

  // Future<int> insertAbsen(Absen absen) async {
  //   final db = await database;
  //   return await db.insert('absen', absen.toMap());
  // }

  Future<int> insertAbsen(Absen absen) async {
  final db = await database;
  print("Mau insert: ${absen.toMap()}");
  final result = await db.insert('absen', absen.toMap());
  print("Hasil insert rowId: $result");
  return result;
}


  // toMap() → convert object Absen jadi Map (key-value) untuk disimpan.
  // Return int → ID row yang berhasil disimpan.

  Future<List<Absen>> getAllAbsen() async {
    final db = await database;
    final result = await db.query('absen', orderBy: 'id DESC');
    return result.map((map) => Absen.fromMap(map)).toList();
  }

  // Ambil semua data dari tabel absen, urutkan dari terbaru ke lama (id DESC).
  // fromMap() → ubah Map dari database jadi object Absen.
  // Hasil akhirnya → list berisi Absen.
}
