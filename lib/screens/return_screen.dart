import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/member.dart';
import '../models/borrow_record.dart';

class ReturnScreen extends StatefulWidget {
  final Member member;

  const ReturnScreen({super.key, required this.member});

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  List<BorrowRecord> _borrowedRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBorrowedRecords();
  }

  Future<void> _loadBorrowedRecords() async {
    setState(() => _isLoading = true);
    try {
      final records =
          await DatabaseHelper.instance.getCurrentlyBorrowedByMember(widget.member.id!);
      setState(() {
        _borrowedRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _returnBook(BorrowRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('ยืนยันการคืนหนังสือ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ชื่อหนังสือ: ${record.bookTitle ?? ""}'),
            const SizedBox(height: 4),
            Text('วันที่ยืม: ${record.borrowDate}'),
            Text('กำหนดคืน: ${record.dueDate}'),
            const SizedBox(height: 12),
            // ตรวจสอบว่าเลยกำหนดหรือไม่
            Builder(builder: (context) {
              try {
                final dueDate = DateTime.parse(record.dueDate);
                final now = DateTime.now();
                if (now.isAfter(dueDate)) {
                  final overdueDays = now.difference(dueDate).inDays;
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_rounded,
                            color: Colors.red.shade700, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'เลยกำหนดคืน $overdueDays วัน',
                            style: TextStyle(
                                color: Colors.red.shade700, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              } catch (_) {}
              return const SizedBox.shrink();
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('คืนหนังสือ'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await DatabaseHelper.instance.returnBook(record.id!, record.bookId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('คืนหนังสือ "${record.bookTitle}" สำเร็จ'),
            backgroundColor: Colors.green,
          ),
        );
        _loadBorrowedRecords();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('เกิดข้อผิดพลาด: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('คืนหนังสือ'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _borrowedRecords.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline_rounded,
                          size: 64, color: Colors.green.shade300),
                      const SizedBox(height: 16),
                      const Text(
                        'ไม่มีหนังสือที่ต้องคืน',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'คุณไม่มีหนังสือที่กำลังยืมอยู่',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBorrowedRecords,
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
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            width: 50,
                            height: 65,
                            decoration: BoxDecoration(
                              color: isOverdue
                                  ? Colors.red.shade50
                                  : Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isOverdue
                                  ? Icons.warning_rounded
                                  : Icons.book_rounded,
                              color: isOverdue
                                  ? Colors.red.shade700
                                  : Colors.orange.shade700,
                              size: 30,
                            ),
                          ),
                          title: Text(
                            record.bookTitle ?? 'ไม่ทราบชื่อหนังสือ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('วันที่ยืม: ${record.borrowDate}'),
                              Text(
                                'กำหนดคืน: ${record.dueDate}',
                                style: TextStyle(
                                  color: isOverdue ? Colors.red : null,
                                  fontWeight:
                                      isOverdue ? FontWeight.bold : null,
                                ),
                              ),
                              if (isOverdue)
                                Text(
                                  'เลยกำหนดคืน!',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          trailing: ElevatedButton.icon(
                            onPressed: () => _returnBook(record),
                            icon: const Icon(
                                Icons.assignment_return_rounded,
                                size: 18),
                            label: const Text('คืน'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
