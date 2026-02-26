class BorrowRecord {
  final int? id;
  final int memberId;
  final int bookId;
  final String borrowDate;
  final String dueDate;
  final String? returnDate;
  final String status; // 'borrowing' or 'returned'

  // join fields
  final String? memberName;
  final String? bookTitle;

  BorrowRecord({
    this.id,
    required this.memberId,
    required this.bookId,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    this.status = 'borrowing',
    this.memberName,
    this.bookTitle,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'member_id': memberId,
      'book_id': bookId,
      'borrow_date': borrowDate,
      'due_date': dueDate,
      'return_date': returnDate,
      'status': status,
    };
  }

  factory BorrowRecord.fromMap(Map<String, dynamic> map) {
    return BorrowRecord(
      id: map['id'] as int?,
      memberId: map['member_id'] as int,
      bookId: map['book_id'] as int,
      borrowDate: map['borrow_date'] as String,
      dueDate: map['due_date'] as String,
      returnDate: map['return_date'] as String?,
      status: map['status'] as String? ?? 'borrowing',
      memberName: map['member_name'] as String?,
      bookTitle: map['book_title'] as String?,
    );
  }
}
