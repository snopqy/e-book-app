import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/member.dart';
import '../models/book.dart';
import '../models/borrow_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ebook_library.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // ตาราง members (สมาชิก)
    await db.execute('''
      CREATE TABLE members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        fullname TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        created_at TEXT NOT NULL
      )
    ''');

    // ตาราง books (หนังสือ)
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        isbn TEXT NOT NULL,
        category TEXT NOT NULL,
        is_available INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // ตาราง borrow_records (ประวัติการยืมคืน)
    await db.execute('''
      CREATE TABLE borrow_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        borrow_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        return_date TEXT,
        status TEXT NOT NULL DEFAULT 'borrowing',
        FOREIGN KEY (member_id) REFERENCES members (id),
        FOREIGN KEY (book_id) REFERENCES books (id)
      )
    ''');

    // เพิ่มข้อมูลตัวอย่าง
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // ข้อมูลผู้ดูแลระบบ
    await db.insert('members', {
      'username': 'admin',
      'password': 'admin1234',
      'fullname': 'ผู้ดูแลระบบ',
      'email': 'admin@library.com',
      'phone': '0800000000',
      'role': 'admin',
      'created_at': now,
    });

    // ข้อมูลสมาชิกตัวอย่าง 3 คน
    await db.insert('members', {
      'username': 'somchai',
      'password': '1234',
      'fullname': 'สมชาย ใจดี',
      'email': 'somchai@email.com',
      'phone': '0812345678',
      'role': 'user',
      'created_at': now,
    });

    await db.insert('members', {
      'username': 'somying',
      'password': '1234',
      'fullname': 'สมหญิง รักเรียน',
      'email': 'somying@email.com',
      'phone': '0823456789',
      'role': 'user',
      'created_at': now,
    });

    await db.insert('members', {
      'username': 'wichai',
      'password': '1234',
      'fullname': 'วิชัย เก่งกาจ',
      'email': 'wichai@email.com',
      'phone': '0834567890',
      'role': 'user',
      'created_at': now,
    });

    // ข้อมูลหนังสือตัวอย่าง 5 เล่ม
    await db.insert('books', {
      'title': 'Flutter in Action',
      'author': 'Eric Windmill',
      'isbn': '978-1617296147',
      'category': 'เทคโนโลยี',
      'is_available': 1,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Clean Code',
      'author': 'Robert C. Martin',
      'isbn': '978-0132350884',
      'category': 'เทคโนโลยี',
      'is_available': 1,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Harry Potter and the Philosopher\'s Stone',
      'author': 'J.K. Rowling',
      'isbn': '978-0747532699',
      'category': 'นิยาย',
      'is_available': 1,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'The Art of War',
      'author': 'Sun Tzu',
      'isbn': '978-1599869773',
      'category': 'ปรัชญา',
      'is_available': 1,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Database System Concepts',
      'author': 'Abraham Silberschatz',
      'isbn': '978-0078022159',
      'category': 'เทคโนโลยี',
      'is_available': 1,
      'created_at': now,
    });

    // ประวัติการยืมตัวอย่าง 3 รายการ
    await db.insert('borrow_records', {
      'member_id': 2, // somchai
      'book_id': 1,   // Flutter in Action
      'borrow_date': '2025-02-20',
      'due_date': '2025-03-06',
      'return_date': '2025-03-01',
      'status': 'returned',
    });

    await db.insert('borrow_records', {
      'member_id': 3, // somying
      'book_id': 3,   // Harry Potter
      'borrow_date': '2025-02-22',
      'due_date': '2025-03-08',
      'return_date': '2025-03-05',
      'status': 'returned',
    });

    await db.insert('borrow_records', {
      'member_id': 4, // wichai
      'book_id': 2,   // Clean Code
      'borrow_date': '2025-02-25',
      'due_date': '2025-03-11',
      'return_date': null,
      'status': 'borrowing',
    });

    // อัปเดตสถานะหนังสือ Clean Code เป็นถูกยืม
    await db.update(
      'books',
      {'is_available': 0},
      where: 'id = ?',
      whereArgs: [2],
    );
  }

  // ==================== MEMBER OPERATIONS ====================

  Future<Member?> login(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'members',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (result.isNotEmpty) {
      return Member.fromMap(result.first);
    }
    return null;
  }

  Future<int> registerMember(Member member) async {
    final db = await database;
    return await db.insert('members', member.toMap());
  }

  Future<bool> isUsernameExists(String username) async {
    final db = await database;
    final result = await db.query(
      'members',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  Future<List<Member>> getAllMembers() async {
    final db = await database;
    final result = await db.query('members', where: 'role = ?', whereArgs: ['user']);
    return result.map((map) => Member.fromMap(map)).toList();
  }

  // ==================== BOOK OPERATIONS ====================

  Future<int> insertBook(Book book) async {
    final db = await database;
    return await db.insert('books', book.toMap());
  }

  Future<List<Book>> getAllBooks() async {
    final db = await database;
    final result = await db.query('books', orderBy: 'id DESC');
    return result.map((map) => Book.fromMap(map)).toList();
  }

  Future<List<Book>> getAvailableBooks() async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'is_available = ?',
      whereArgs: [1],
    );
    return result.map((map) => Book.fromMap(map)).toList();
  }

  Future<List<Book>> getBorrowedBooks() async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'is_available = ?',
      whereArgs: [0],
    );
    return result.map((map) => Book.fromMap(map)).toList();
  }

  // ==================== BORROW OPERATIONS ====================

  Future<int> borrowBook(int memberId, int bookId) async {
    final db = await database;
    final now = DateTime.now();
    final dueDate = now.add(Duration(days: 14));

    // บันทึกการยืม
    final id = await db.insert('borrow_records', {
      'member_id': memberId,
      'book_id': bookId,
      'borrow_date': now.toIso8601String().split('T')[0],
      'due_date': dueDate.toIso8601String().split('T')[0],
      'return_date': null,
      'status': 'borrowing',
    });

    // อัปเดตสถานะหนังสือ
    await db.update(
      'books',
      {'is_available': 0},
      where: 'id = ?',
      whereArgs: [bookId],
    );

    return id;
  }

  Future<void> returnBook(int recordId, int bookId) async {
    final db = await database;
    final now = DateTime.now();

    // อัปเดตบันทึกการยืม
    await db.update(
      'borrow_records',
      {
        'return_date': now.toIso8601String().split('T')[0],
        'status': 'returned',
      },
      where: 'id = ?',
      whereArgs: [recordId],
    );

    // อัปเดตสถานะหนังสือ
    await db.update(
      'books',
      {'is_available': 1},
      where: 'id = ?',
      whereArgs: [bookId],
    );
  }

  Future<List<BorrowRecord>> getBorrowHistory(int memberId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT br.*, m.fullname as member_name, b.title as book_title
      FROM borrow_records br
      JOIN members m ON br.member_id = m.id
      JOIN books b ON br.book_id = b.id
      WHERE br.member_id = ?
      ORDER BY br.id DESC
    ''', [memberId]);
    return result.map((map) => BorrowRecord.fromMap(map)).toList();
  }

  Future<List<BorrowRecord>> getAllBorrowRecords() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT br.*, m.fullname as member_name, b.title as book_title
      FROM borrow_records br
      JOIN members m ON br.member_id = m.id
      JOIN books b ON br.book_id = b.id
      ORDER BY br.id DESC
    ''');
    return result.map((map) => BorrowRecord.fromMap(map)).toList();
  }

  Future<List<BorrowRecord>> getCurrentlyBorrowedByMember(int memberId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT br.*, m.fullname as member_name, b.title as book_title
      FROM borrow_records br
      JOIN members m ON br.member_id = m.id
      JOIN books b ON br.book_id = b.id
      WHERE br.member_id = ? AND br.status = 'borrowing'
      ORDER BY br.id DESC
    ''', [memberId]);
    return result.map((map) => BorrowRecord.fromMap(map)).toList();
  }

  Future<List<BorrowRecord>> getAllCurrentlyBorrowed() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT br.*, m.fullname as member_name, b.title as book_title
      FROM borrow_records br
      JOIN members m ON br.member_id = m.id
      JOIN books b ON br.book_id = b.id
      WHERE br.status = 'borrowing'
      ORDER BY br.id DESC
    ''');
    return result.map((map) => BorrowRecord.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
