import 'package:flutter/material.dart';
import '../../helpers/database_helper.dart';
import '../../models/borrow_record.dart';

class AdminBorrowedBooksScreen extends StatefulWidget {
  const AdminBorrowedBooksScreen({super.key});

  @override
  State<AdminBorrowedBooksScreen> createState() =>
      _AdminBorrowedBooksScreenState();
}

class _AdminBorrowedBooksScreenState extends State<AdminBorrowedBooksScreen> {
  List<BorrowRecord> _borrowedRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBorrowedBooks();
  }

  Future<void> _loadBorrowedBooks() async {
    setState(() => _isLoading = true);
    try {
      final records = await DatabaseHelper.instance.getAllCurrentlyBorrowed();
      setState(() {
        _borrowedRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('หนังสือที่ถูกยืม'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadBorrowedBooks,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _borrowedRecords.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 64, color: Colors.green.shade300),
                      const SizedBox(height: 16),
                      const Text(
                        'ไม่มีหนังสือที่ถูกยืมในขณะนี้',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Summary bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.deepOrange.shade50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bookmark_rounded,
                              color: Colors.deepOrange.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'หนังสือที่ถูกยืม: ${_borrowedRecords.length} เล่ม',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange.shade700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadBorrowedBooks,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _borrowedRecords.length,
                          itemBuilder: (context, index) {
                            final record = _borrowedRecords[index];
                            bool isOverdue = false;
                            try {
                              isOverdue = DateTime.now()
                                  .isAfter(DateTime.parse(record.dueDate));
                            } catch (_) {}

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.book_rounded,
                                          color: isOverdue
                                              ? Colors.red
                                              : Colors.deepOrange,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            record.bookTitle ?? 'ไม่ทราบชื่อ',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        if (isOverdue)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'เลยกำหนด',
                                              style: TextStyle(
                                                color: Colors.red.shade800,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const Divider(height: 14),
                                    _buildInfoRow(
                                      Icons.person_rounded,
                                      'ผู้ยืม',
                                      record.memberName ?? '-',
                                    ),
                                    const SizedBox(height: 4),
                                    _buildInfoRow(
                                      Icons.calendar_today_rounded,
                                      'วันที่ยืม',
                                      record.borrowDate,
                                    ),
                                    const SizedBox(height: 4),
                                    _buildInfoRow(
                                      Icons.event_rounded,
                                      'กำหนดคืน',
                                      record.dueDate,
                                      isWarning: isOverdue,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {bool isWarning = false}) {
    return Row(
      children: [
        Icon(icon,
            size: 16,
            color: isWarning ? Colors.red.shade600 : Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: isWarning ? Colors.red.shade600 : Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: isWarning ? Colors.red.shade700 : null,
          ),
        ),
      ],
    );
  }
}
