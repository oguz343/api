import 'dart:async';
import 'package:flutter/material.dart';
import 'package:api/models/lookup_model.dart';
import 'package:api/services/borrow_service.dart';

class BorrowCreateScreen extends StatefulWidget {
  const BorrowCreateScreen({super.key});

  @override
  State<BorrowCreateScreen> createState() => _BorrowCreateScreenState();
}

class _BorrowCreateScreenState extends State<BorrowCreateScreen> {
  final BorrowService _borrowService = BorrowService();

  final TextEditingController _bookSearchController = TextEditingController();
  final TextEditingController _memberSearchController = TextEditingController();

  List<LookupModel> _books = [];
  List<LookupModel> _members = [];

  int? _selectedBookId;
  int? _selectedMemberId;

  bool _isLoading = true;
  bool _isSaving = false;

  Timer? _bookDebounce;
  Timer? _memberDebounce;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _borrowService.getAvailableBooks(),
        _borrowService.getActiveMembers(),
      ]);

      setState(() {
        _books = results[0];
        _members = results[1];
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onBookSearchChanged(String value) {
    _bookDebounce?.cancel();
    _bookDebounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final books = await _borrowService.getAvailableBooks(searchTerm: value);
        setState(() {
          _books = books;
          if (_selectedBookId != null &&
              !_books.any((x) => x.id == _selectedBookId)) {
            _selectedBookId = null;
          }
        });
      } catch (_) {}
    });
  }

  void _onMemberSearchChanged(String value) {
    _memberDebounce?.cancel();
    _memberDebounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final members = await _borrowService.getActiveMembers(searchTerm: value);
        setState(() {
          _members = members;
          if (_selectedMemberId != null &&
              !_members.any((x) => x.id == _selectedMemberId)) {
            _selectedMemberId = null;
          }
        });
      } catch (_) {}
    });
  }

  Future<void> _save() async {
    if (_selectedBookId == null || _selectedMemberId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kitap ve üye seçmelisin.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _borrowService.createBorrow(
        bookId: _selectedBookId!,
        memberId: _selectedMemberId!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kitap başarıyla ödünç verildi.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _bookSearchController.dispose();
    _memberSearchController.dispose();
    _bookDebounce?.cancel();
    _memberDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödünç Ver'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _bookSearchController,
                  onChanged: _onBookSearchChanged,
                  decoration: const InputDecoration(
                    labelText: 'Kitap Ara',
                    hintText: 'Kitap adına göre ara...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _selectedBookId,
                  decoration: const InputDecoration(
                    labelText: 'Kitap Seç',
                    border: OutlineInputBorder(),
                  ),
                  items: _books
                      .map(
                        (e) => DropdownMenuItem<int>(
                          value: e.id,
                          child: Text(e.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedBookId = value);
                  },
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _memberSearchController,
                  onChanged: _onMemberSearchChanged,
                  decoration: const InputDecoration(
                    labelText: 'Üye Ara',
                    hintText: 'Ad, okul no, sınıf ile ara...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _selectedMemberId,
                  decoration: const InputDecoration(
                    labelText: 'Üye Seç',
                    border: OutlineInputBorder(),
                  ),
                  items: _members
                      .map(
                        (e) => DropdownMenuItem<int>(
                          value: e.id,
                          child: Text(e.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedMemberId = value);
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: Text(_isSaving ? 'Kaydediliyor...' : 'Ödünç Ver'),
                ),
              ],
            ),
    );
  }
}