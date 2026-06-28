import 'package:sqflite/sqflite.dart';

import 'app_db.dart';
import 'person.dart';

class PeopleRepository {
  PeopleRepository._();
  static final PeopleRepository instance = PeopleRepository._();

  static const String _table = 'people';

  Future<Database> get _db async => AppDb.instance.db;

  Future<List<Person>> getAllPeople() async {
    final db = await _db;

    final rows = await db.query(
      _table,
      orderBy: 'id ASC',
    );

    return rows.map((m) => Person.fromMap(m)).toList();
  }

  /// ✅ Matches: PeopleRepository.instance.addPerson(name);
  /// You can still pass extra named args if needed.
  Future<int> addPerson(
      String name, {
        String gender = 'male',
        bool active = true,
        String? address,
        String? phone,
      }) async {
    final db = await _db;

    final id = await db.insert(
      _table,
      <String, Object?>{
        'name': name,
        'gender': gender,
        'active': active ? 1 : 0,
        'address': address,
        'phone': phone,

        // default order values
        'mon_l': 0, 'mon_a': 0, 'mon_b': 0, 'mon_c': 0,
        'tue_l': 0, 'tue_a': 0, 'tue_b': 0, 'tue_c': 0,
        'wed_l': 0, 'wed_a': 0, 'wed_b': 0, 'wed_c': 0, 'wed_s': 0,
        'thu_l': 0, 'thu_a': 0, 'thu_b': 0, 'thu_c': 0,
        'fri_l': 0, 'fri_a': 0, 'fri_b': 0, 'fri_c': 0, 'fri_s': 0,

        // half flags default OFF
        'mon_a_half': 0, 'mon_b_half': 0, 'mon_c_half': 0,
        'tue_a_half': 0, 'tue_b_half': 0, 'tue_c_half': 0,
        'wed_a_half': 0, 'wed_b_half': 0, 'wed_c_half': 0,
        'thu_a_half': 0, 'thu_b_half': 0, 'thu_c_half': 0,
        'fri_a_half': 0, 'fri_b_half': 0, 'fri_c_half': 0,

        // split quantities (full + half) for A/B/C
        'mon_a_full': 0, 'mon_a_half_qty': 0,
        'mon_b_full': 0, 'mon_b_half_qty': 0,
        'mon_c_full': 0, 'mon_c_half_qty': 0,
        'tue_a_full': 0, 'tue_a_half_qty': 0,
        'tue_b_full': 0, 'tue_b_half_qty': 0,
        'tue_c_full': 0, 'tue_c_half_qty': 0,
        'wed_a_full': 0, 'wed_a_half_qty': 0,
        'wed_b_full': 0, 'wed_b_half_qty': 0,
        'wed_c_full': 0, 'wed_c_half_qty': 0,
        'thu_a_full': 0, 'thu_a_half_qty': 0,
        'thu_b_full': 0, 'thu_b_half_qty': 0,
        'thu_c_full': 0, 'thu_c_half_qty': 0,
        'fri_a_full': 0, 'fri_a_half_qty': 0,
        'fri_b_full': 0, 'fri_b_half_qty': 0,
        'fri_c_full': 0, 'fri_c_half_qty': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    return id;
  }

  Future<void> deletePerson(int id) async {
    final db = await _db;

    await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// ✅ Added for people_page.dart
  /// Keep it flexible: you can update name/address/phone/gender/active.
  Future<void> updatePerson({
    required int id,
    required String name,
    String? address,
    String? phone,
    String? gender,
    bool? active,
  }) async {
    final db = await _db;

    final data = <String, Object?>{
      'name': name,
      'address': address,
      'phone': phone,
    };

    if (gender != null) data['gender'] = gender;
    if (active != null) data['active'] = active ? 1 : 0;

    await db.update(
      _table,
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Used by the big popup editor (values + half flags)
  Future<void> updateOrderValues({
    required int personId,
    required Map<String, int> values,
  }) async {
    final db = await _db;

    final sanitized = <String, Object?>{};
    for (final e in values.entries) {
      sanitized[e.key] = e.value;
    }

    await db.update(
      _table,
      sanitized,
      where: 'id = ?',
      whereArgs: [personId],
    );
  }
}
