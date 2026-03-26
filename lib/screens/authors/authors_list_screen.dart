import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/author_model.dart';
import '../../services/author_service.dart';
import 'author_form_screen.dart';
import 'passive_authors_screen.dart';

class AuthorsListScreen extends StatefulWidget {
  const AuthorsListScreen({super.key});

  @override
  State<AuthorsListScreen> createState() => _AuthorsListScreenState();
}

class _AuthorsListScreenState extends State<AuthorsListScreen> {
  final AuthorService _authorService = AuthorService();
  final TextEditingController _searchController = TextEditingController();

  List<AuthorModel> _authors = [];
  bool _isLoading = true;
  String _error = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadAuthors();
  }

  Future<void> _loadAuthors({String? search}) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final authors = await _authorService.getActiveAuthors(searchTerm: search);
      setState(() {
        _authors = authors;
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
      _loadAuthors(search: value);
    });
  }

  Future<void> _goToCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AuthorFormScreen()),
    );
    _loadAuthors(search: _searchController.text);
  }

  Future<void> _goToEdit(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AuthorFormScreen(authorId: id)),
    );
    _loadAuthors(search: _searchController.text);
  }

  Future<void> _passiveAuthor(AuthorModel author) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pasife Al'),
        content: Text('${author.fullName} pasife alınsın mı?'),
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
      await _authorService.passiveAuthor(author.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yazar pasife alındı.')),
      );
      _loadAuthors(search: _searchController.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _goToPassiveAuthors() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PassiveAuthorsScreen()),
    );
    _loadAuthors(search: _searchController.text);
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
        title: const Text('Yazarlar'),
        actions: [
          IconButton(
            onPressed: _goToPassiveAuthors,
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
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Yazar ara...',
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
                    : _authors.isEmpty
                        ? const Center(child: Text('Yazar bulunamadı.'))
                        : RefreshIndicator(
                            onRefresh: () =>
                                _loadAuthors(search: _searchController.text),
                            child: ListView.builder(
                              itemCount: _authors.length,
                              itemBuilder: (context, index) {
                                final author = _authors[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    title: Text(author.fullName),
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _goToEdit(author.id);
                                        } else if (value == 'passive') {
                                          _passiveAuthor(author);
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