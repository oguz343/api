import 'package:flutter/material.dart';
import '../../models/book_model.dart';
import '../../services/book_service.dart';

class PassiveBooksScreen extends StatefulWidget {
  const PassiveBooksScreen({super.key});

  @override
  State<PassiveBooksScreen> createState() => _PassiveBooksScreenState();
}

class _PassiveBooksScreenState extends State<PassiveBooksScreen> {
  final BookService _bookService = BookService();

  List<BookModel> _books = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final books = await _bookService.getPassiveBooks();
      setState(() {
        _books = books;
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

  Future<void> _activate(BookModel book) async {
    try {
      await _bookService.activateBook(book.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kitap tekrar aktif hale getirildi.')),
      );
      _loadBooks();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pasif Kitaplar'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _books.isEmpty
                  ? const Center(child: Text('Pasif kitap bulunamadı.'))
                  : RefreshIndicator(
                      onRefresh: _loadBooks,
                      child: ListView.builder(
                        itemCount: _books.length,
                        itemBuilder: (context, index) {
                          final book = _books[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              title: Text(book.bookName),
                              subtitle: Text(
                                '${book.authorFullName}\n${book.categoryName} • Stok: ${book.stock}',
                              ),
                              isThreeLine: true,
                              trailing: ElevatedButton(
                                onPressed: () => _activate(book),
                                child: const Text('Aktif Et'),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}