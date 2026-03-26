import 'package:flutter/material.dart';
import '../../models/book_model.dart';
import '../../models/lookup_model.dart';
import '../../services/book_service.dart';

class BookFormScreen extends StatefulWidget {
  final int? bookId;

  const BookFormScreen({super.key, this.bookId});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final BookService _bookService = BookService();

  final _bookNameController = TextEditingController();
  final _stockController = TextEditingController();

  List<LookupModel> _categories = [];
  List<LookupModel> _authors = [];

  int? _selectedCategoryId;
  int? _selectedAuthorId;

  bool _isLoading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.bookId != null;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final categories = await _bookService.getCategories();
      final authors = await _bookService.getAuthors();

      BookModel? book;
      if (_isEdit) {
        book = await _bookService.getBookById(widget.bookId!);
      }

      setState(() {
        _categories = categories;
        _authors = authors;

        if (book != null) {
          _bookNameController.text = book.bookName;
          _stockController.text = book.stock.toString();
          _selectedCategoryId = book.categoryId;
          _selectedAuthorId = book.authorId;
        }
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null || _selectedAuthorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori ve yazar seçmelisin.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final book = BookModel(
      id: widget.bookId ?? 0,
      bookName: _bookNameController.text.trim(),
      stock: int.tryParse(_stockController.text.trim()) ?? 0,
      categoryId: _selectedCategoryId!,
      categoryName: '',
      authorId: _selectedAuthorId!,
      authorFullName: '',
      isActive: true,
    );

    try {
      if (_isEdit) {
        await _bookService.updateBook(book);
      } else {
        await _bookService.createBook(book);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Kitap güncellendi.' : 'Kitap eklendi.'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName zorunludur.';
    }
    return null;
  }

  @override
  void dispose() {
    _bookNameController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Kitap Düzenle' : 'Kitap Ekle'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _bookNameController,
                      decoration: const InputDecoration(
                        labelText: 'Kitap Adı',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _requiredValidator(value, 'Kitap adı'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stok',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => _requiredValidator(value, 'Stok'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(e.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedCategoryId = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedAuthorId,
                      decoration: const InputDecoration(
                        labelText: 'Yazar',
                        border: OutlineInputBorder(),
                      ),
                      items: _authors
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(e.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedAuthorId = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _save,
                      child: Text(_isEdit ? 'Güncelle' : 'Kaydet'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}