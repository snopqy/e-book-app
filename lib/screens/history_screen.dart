import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/member.dart';
import '../models/borrow_record.dart';

class HistoryScreen extends StatefulWidget {
  final Member member;

  const HistoryScreen({super.key, required this.member});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<BorrowRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final records =
          await DatabaseHelper.instance.getBorrowHistory(widget.member.id!);
      setState(() {
        _records = records;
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
        title: const Text('ประวัติการยืมคืน'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'ยังไม่มีประวัติการยืมคืน',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadHistory,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _records.length,
                    itemBuilder: (context, index) {
                      final record = _records[index];
                      final isBorrowing = record.status == 'borrowing';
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
                                    isBorrowing
                                        ? Icons.bookmark_rounded
                                        : Icons.check_circle_rounded,
                                    color: isBorrowing
                                        ? Colors.orange
                                        : Colors.green,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      record.bookTitle ?? 'ไม่ทราบชื่อ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isBorrowing
                                          ? Colors.orange.shade100
                                          : Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      isBorrowing ? 'กำลังยืม' : 'คืนแล้ว',
                                      style: TextStyle(
                                        color: isBorrowing
                                            ? Colors.orange.shade800
                                            : Colors.green.shade800,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              _buildInfoRow(
                                  Icons.calendar_today_rounded,
                                  'วันที่ยืม',
                                  record.borrowDate),
                              const SizedBox(height: 4),
                              _buildInfoRow(
                                  Icons.event_rounded,
                                  'กำหนดคืน',
                                  record.dueDate),
                              if (record.returnDate != null) ...[
                                const SizedBox(height: 4),
                                _buildInfoRow(
                                    Icons.check_rounded,
                                    'วันที่คืน',
                                    record.returnDate!),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
      ],
    );
  }
}
