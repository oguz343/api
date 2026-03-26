import 'dart:async';
import 'package:flutter/material.dart';
import 'package:api/models/borrow_model.dart';
import 'package:api/services/borrow_service.dart';
import 'package:api/screens/borrows/borrow_create_screen.dart';

class BorrowsListScreen extends StatefulWidget {
  const BorrowsListScreen({super.key});

  @override
  State<BorrowsListScreen> createState() => _BorrowsListScreenState();
}

class _BorrowsListScreenState extends State<BorrowsListScreen>
    with SingleTickerProviderStateMixin {
  final BorrowService _borrowService = BorrowService();
  final TextEditingController _searchController = TextEditingController();

  late TabController _tabController;

  List<BorrowModel> _activeBorrows = [];
  List<BorrowModel> _returnedBorrows = [];

  bool _isLoading = true;
  String _error = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBorrows();
  }

  Future<void> _loadBorrows({String? search}) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final active = await _borrowService.getActiveBorrows(searchTerm: search);
      final returned =
          await _borrowService.getReturnedBorrows(searchTerm: search);

      setState(() {
        _activeBorrows = active;
        _returnedBorrows = returned;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _loadBorrows(search: value);
    });
  }

  Future<void> _goToCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BorrowCreateScreen()),
    );
    _loadBorrows(search: _searchController.text);
  }

  Future<void> _returnBorrow(BorrowModel borrow) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('İade Al'),
        content: Text('${borrow.bookName} kitabı iade alınsın mı?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Evet'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _borrowService.returnBorrow(borrow.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kitap başarıyla iade alındı.')),
      );
      _loadBorrows(search: _searchController.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Widget _buildBorrowList(List<BorrowModel> items, {required bool isActive}) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          isActive
              ? 'Aktif ödünç kaydı bulunamadı.'
              : 'İade edilmiş kayıt bulunamadı.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadBorrows(search: _searchController.text),
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final borrow = items[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(borrow.bookName),
              subtitle: Text(
                '${borrow.memberFullName}\n'
                'Ödünç: ${borrow.borrowDate.day}.${borrow.borrowDate.month}.${borrow.borrowDate.year}'
                '${borrow.returnDate != null ? '\nİade: ${borrow.returnDate!.day}.${borrow.returnDate!.month}.${borrow.returnDate!.year}' : ''}',
              ),
              isThreeLine: true,
              trailing: isActive
                  ? ElevatedButton(
                      onPressed: () => _returnBorrow(borrow),
                      child: const Text('İade Al'),
                    )
                  : const Icon(Icons.check_circle, color: Colors.green),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödünç İşlemleri'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Aktif'),
            Tab(text: 'İade Edilenler'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToCreate,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Kitap, üye, okul no, sınıf ara...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error.isNotEmpty
                    ? Center(child: Text(_error))
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildBorrowList(_activeBorrows, isActive: true),
                          _buildBorrowList(_returnedBorrows, isActive: false),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}