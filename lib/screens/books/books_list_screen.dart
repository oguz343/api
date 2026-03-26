import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/book_model.dart';
import '../../models/lookup_model.dart';
import '../../services/book_service.dart';
import 'book_form_screen.dart';
import 'passive_books_screen.dart';

class BooksListScreen extends StatefulWidget {
  const BooksListScreen({super.key});

  @override
  State<BooksListScreen> createState() => _BooksListScreenState();
}

class _BooksListScreenState extends State<BooksListScreen> {
  final BookService _bookService = BookService();
  final TextEditingController _searchController = TextEditingController();

  List<BookModel> _books = [];
  List<LookupModel> _categories = [];
  List<LookupModel> _authors = [];

  bool _isLoading = true;
  String _error = '';
  Timer? _debounce;

  int? _selectedCategoryId;
  int? _selectedAuthorId;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final results = await Future.wait([
        _bookService.getCategories(),
        _bookService.getAuthors(),
        _bookService.getActiveBooks(),
      ]);

      setState(() {
        _categories = results[0] as List<LookupModel>;
        _authors = results[1] as List<LookupModel>;
        _books = results[2] as List<BookModel>;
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

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final books = await _bookService.getActiveBooks(
        searchTerm: _searchController.text,
        categoryId: _selectedCategoryId,
        authorId: _selectedAuthorId,
      );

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

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _loadBooks();
    });
  }

  Future<void> _goToCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookFormScreen()),
    );
    _loadBooks();
  }

  Future<void> _goToEdit(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookFormScreen(bookId: id)),
    );
    _loadBooks();
  }

  Future<void> _passiveBook(BookModel book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pasife Al'),
        content: Text('${book.bookName} pasife alınsın mı?'),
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
      await _bookService.passiveBook(book.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kitap pasife alındı.')),
      );
      _loadBooks();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _goToPassiveBooks() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PassiveBooksScreen()),
    );
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitaplar'),
        actions: [
          IconButton(
            onPressed: _goToPassiveBooks,
            icon: const Icon(Icons.archive_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToCreate,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Kitap ara...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('Tümü'),
                      ),
                      ..._categories.map(
                        (e) => DropdownMenuItem<int>(
                          value: e.id,
                          child: Text(e.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedCategoryId = value);
                      _loadBooks();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedAuthorId,
                    decoration: const InputDecoration(
                      labelText: 'Yazar',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('Tümü'),
                      ),
                      ..._authors.map(
                        (e) => DropdownMenuItem<int>(
                          value: e.id,
                          child: Text(e.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedAuthorId = value);
                      _loadBooks();
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error.isNotEmpty
                    ? Center(child: Text(_error))
                    : _books.isEmpty
                        ? const Center(child: Text('Kitap bulunamadı.'))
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
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _goToEdit(book.id);
                                        } else if (value == 'passive') {
                                          _passiveBook(book);
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Düzenle'),
                                        ),
                                        PopupMenuItem(
                                          value: 'passive',
                                          child: Text('Pasife Al'),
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
}