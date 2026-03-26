import 'package:flutter/material.dart';
import '../../models/author_model.dart';
import '../../services/author_service.dart';

class PassiveAuthorsScreen extends StatefulWidget {
  const PassiveAuthorsScreen({super.key});

  @override
  State<PassiveAuthorsScreen> createState() => _PassiveAuthorsScreenState();
}

class _PassiveAuthorsScreenState extends State<PassiveAuthorsScreen> {
  final AuthorService _authorService = AuthorService();

  List<AuthorModel> _authors = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadAuthors();
  }

  Future<void> _loadAuthors() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final authors = await _authorService.getPassiveAuthors();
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

  Future<void> _activate(AuthorModel author) async {
    try {
      await _authorService.activateAuthor(author.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yazar tekrar aktif hale getirildi.')),
      );
      _loadAuthors();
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
        title: const Text('Pasif Yazarlar'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _authors.isEmpty
                  ? const Center(child: Text('Pasif yazar bulunamadı.'))
                  : RefreshIndicator(
                      onRefresh: _loadAuthors,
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
                              trailing: ElevatedButton(
                                onPressed: () => _activate(author),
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