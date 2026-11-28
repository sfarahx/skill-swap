import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'models.dart';

// The only class that opens, creates and queries the database.
// Every screen goes through this class.
class DatabaseHelper {
  // singleton: the whole app shares one DatabaseHelper
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  Database? _db;

  // colours given to new accounts, one after the other
  final List<int> _avatarColors = [
    0xFFFFD8B4,
    0xFFF4B8B8,
    0xFFF3DDF4,
    0xFFC7E8D5,
    0xFFBDD8FF,
  ];

  // opens the database the first time it is needed, then reuses it
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    String path = 'skill_swap.db';

    if (kIsWeb) {
      // Chrome needs the web version of sqflite
      databaseFactory = databaseFactoryFfiWeb;
    } else {
      path = p.join(await getDatabasesPath(), 'skill_swap.db');
    }

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // runs only once, when the database file does not exist yet
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        headline TEXT NOT NULL DEFAULT '',
        bio TEXT NOT NULL DEFAULT '',
        phone TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        avatar_color INTEGER NOT NULL
      )
    ''');

    // type is 'offer' or 'want'
    await db.execute('''
      CREATE TABLE skills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // requester_learns / requester_teaches are from the REQUESTER's point of view
    // status is 'Pending', 'Accepted' or 'Declined'
    await db.execute('''
      CREATE TABLE swaps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        requester_id INTEGER NOT NULL,
        receiver_id INTEGER NOT NULL,
        requester_learns TEXT NOT NULL,
        requester_teaches TEXT NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY (requester_id) REFERENCES users (id),
        FOREIGN KEY (receiver_id) REFERENCES users (id)
      )
    ''');

    await _seed(db);
  }

  // ---------- demo data ----------

  // demo data so there are users to log in as and to match with
  // every demo user has the password 123456
  Future<void> _seed(Database db) async {
    int sara = await _seedUser(
      db,
      name: 'Sara',
      email: 'sara@email.com',
      color: 0xFFF4B8B8,
      offered: ['Python', 'Graphic Design'],
      wanted: ['UI/UX Design', 'Photography'],
    );

    int alex = await _seedUser(
      db,
      name: 'Alex Morgan',
      headline: 'Product designer building mobile experiences.',
      bio: 'Designer and creative learner who enjoys sharing knowledge.',
      phone: '+974 5000 0000',
      email: 'alex@example.com',
      color: 0xFFFFD8B4,
      offered: ['UI/UX Design', 'Photography'],
      wanted: ['Python', 'Graphic Design'],
    );

    await _seedUser(
      db,
      name: 'Maya Hassan',
      headline: 'Visual designer focused on brand systems and editorial layouts.',
      bio: 'Brand and editorial designer who loves teaching layout and colour.',
      phone: '+974 5000 0001',
      email: 'maya@example.com',
      color: 0xFFF3DDF4,
      offered: ['Photography'],
      wanted: ['Graphic Design'],
    );

    await _seedUser(
      db,
      name: 'Layla Nasser',
      headline: 'Designer who also loves cooking.',
      bio: 'Happy to trade design tips for coding help.',
      phone: '+974 5000 0002',
      email: 'layla@example.com',
      color: 0xFFC7E8D5,
      offered: ['UI/UX Design', 'Cooking'],
      wanted: ['Python', 'Spanish'],
    );

    // no match with Sara, so Browse also shows a "no match" case
    await _seedUser(
      db,
      name: 'Omar Khalid',
      headline: 'Musician learning to code.',
      bio: 'Guitar teacher at weekends.',
      phone: '+974 5000 0003',
      email: 'omar@example.com',
      color: 0xFFBDD8FF,
      offered: ['Guitar'],
      wanted: ['Python'],
    );

    // one request already waiting for Sara, so Accept can be tested right away
    await db.insert('swaps', {
      'requester_id': alex,
      'receiver_id': sara,
      'requester_learns': 'Python',
      'requester_teaches': 'UI/UX Design',
      'status': 'Pending',
    });
  }

  // inserts one user and their skills, returns the new user id
  Future<int> _seedUser(
    Database db, {
    required String name,
    String headline = '',
    String bio = '',
    String phone = '',
    required String email,
    required int color,
    required List<String> offered,
    required List<String> wanted,
  }) async {
    int id = await db.insert('users', {
      'name': name,
      'headline': headline,
      'bio': bio,
      'phone': phone,
      'email': email,
      'password': '123456',
      'avatar_color': color,
    });

    for (String skill in offered) {
      await db.insert('skills', {'user_id': id, 'name': skill, 'type': 'offer'});
    }
    for (String skill in wanted) {
      await db.insert('skills', {'user_id': id, 'name': skill, 'type': 'want'});
    }

    return id;
  }

  // ---------- users ----------

  // turns one row of the users table into an AppUser (and loads its skills)
  Future<AppUser> _userFromRow(Database db, Map<String, Object?> row) async {
    int id = row['id'] as int;

    List<Map<String, Object?>> skillRows = await db.query(
      'skills',
      where: 'user_id = ?',
      whereArgs: [id],
      orderBy: 'id ASC',
    );

    List<String> offered = [];
    List<String> wanted = [];
    for (Map<String, Object?> skill in skillRows) {
      if (skill['type'] == 'offer') {
        offered.add(skill['name'] as String);
      } else {
        wanted.add(skill['name'] as String);
      }
    }

    return AppUser(
      id: id,
      name: row['name'] as String,
      headline: row['headline'] as String,
      bio: row['bio'] as String,
      phone: row['phone'] as String,
      email: row['email'] as String,
      offered: offered,
      wanted: wanted,
      avatarColor: Color(row['avatar_color'] as int),
    );
  }

  // returns the user, or null when the email / password is wrong
  Future<AppUser?> login(String email, String password) async {
    Database db = await database;

    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );

    if (rows.isEmpty) return null;
    return await _userFromRow(db, rows.first);
  }

  // true when another account already uses this email
  // (exceptUserId lets a user keep their own email when editing the profile)
  Future<bool> emailExists(String email, {int exceptUserId = 0}) async {
    Database db = await database;

    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'email = ? AND id != ?',
      whereArgs: [email.trim().toLowerCase(), exceptUserId],
    );

    return rows.isNotEmpty;
  }

  // creates a new account and returns it
  Future<AppUser> registerUser({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    Database db = await database;

    int count =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM users')) ??
        0;

    int id = await db.insert('users', {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'phone': phone.trim(),
      'avatar_color': _avatarColors[count % _avatarColors.length],
    });

    AppUser? user = await getUser(id);
    return user!;
  }

  Future<AppUser?> getUser(int id) async {
    Database db = await database;

    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (rows.isEmpty) return null;
    return await _userFromRow(db, rows.first);
  }

  // everyone except the logged-in user (for the Browse tab)
  Future<List<AppUser>> getOtherUsers(int myId) async {
    Database db = await database;

    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'id != ?',
      whereArgs: [myId],
      orderBy: 'id ASC',
    );

    List<AppUser> users = [];
    for (Map<String, Object?> row in rows) {
      users.add(await _userFromRow(db, row));
    }
    return users;
  }

  // saves the profile and replaces the skills of the user
  Future<void> updateProfile(AppUser user) async {
    Database db = await database;

    await db.transaction((txn) async {
      await txn.update(
        'users',
        {
          'name': user.name,
          'headline': user.headline,
          'bio': user.bio,
          'phone': user.phone,
          'email': user.email.trim().toLowerCase(),
        },
        where: 'id = ?',
        whereArgs: [user.id],
      );

      await txn.delete('skills', where: 'user_id = ?', whereArgs: [user.id]);

      for (String skill in user.offered) {
        await txn.insert('skills', {
          'user_id': user.id,
          'name': skill,
          'type': 'offer',
        });
      }
      for (String skill in user.wanted) {
        await txn.insert('skills', {
          'user_id': user.id,
          'name': skill,
          'type': 'want',
        });
      }
    });
  }

  // ---------- swaps ----------

  // saves a new request sent by requesterId
  // (learn / teach are from the requester's point of view)
  Future<void> addSwap({
    required int requesterId,
    required int receiverId,
    required String learn,
    required String teach,
  }) async {
    Database db = await database;

    // the same request is not saved twice while it is still pending
    List<Map<String, Object?>> existing = await db.query(
      'swaps',
      where:
          'requester_id = ? AND receiver_id = ? AND requester_learns = ? '
          'AND requester_teaches = ? AND status = ?',
      whereArgs: [requesterId, receiverId, learn, teach, 'Pending'],
    );
    if (existing.isNotEmpty) return;

    await db.insert('swaps', {
      'requester_id': requesterId,
      'receiver_id': receiverId,
      'requester_learns': learn,
      'requester_teaches': teach,
      'status': 'Pending',
    });
  }

  // all swaps the user sent or received, seen from the point of view of userId
  Future<List<Swap>> getSwapsFor(int userId) async {
    Database db = await database;

    List<Map<String, Object?>> rows = await db.query(
      'swaps',
      where: 'requester_id = ? OR receiver_id = ?',
      whereArgs: [userId, userId],
      orderBy: 'id ASC',
    );

    List<Swap> swaps = [];
    for (Map<String, Object?> row in rows) {
      bool received = row['receiver_id'] == userId;
      int otherId = (received ? row['requester_id'] : row['receiver_id']) as int;

      AppUser? other = await getUser(otherId);
      if (other == null) continue;

      String requesterLearns = row['requester_learns'] as String;
      String requesterTeaches = row['requester_teaches'] as String;

      // for the receiver, learn and teach are the other way round
      swaps.add(
        Swap(
          id: row['id'] as int,
          otherUser: other,
          skillToLearn: received ? requesterTeaches : requesterLearns,
          skillToTeach: received ? requesterLearns : requesterTeaches,
          status: row['status'] as String,
          received: received,
        ),
      );
    }
    return swaps;
  }

  Future<void> updateSwapStatus(int swapId, String status) async {
    Database db = await database;

    await db.update(
      'swaps',
      {'status': status},
      where: 'id = ?',
      whereArgs: [swapId],
    );
  }
}
