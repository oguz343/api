import 'package:flutter/material.dart';
import '../../models/author_model.dart';
import '../../services/author_service.dart';

class AuthorFormScreen extends StatefulWidget {
  final int? authorId;

  const AuthorFormScreen({super.key, this.authorId});

  @override
  State<AuthorFormScreen> createState() => _AuthorFormScreenState();
}

class _AuthorFormScreenState extends State<AuthorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthorService _authorService = AuthorService();

  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();

  bool _isLoading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.authorId != null;
    if (_isEdit) {
      _loadAuthor();
    }
  }

  Future<void> _loadAuthor() async {
    setState(() => _isLoading = true);

    try {
      final author = await _authorService.getAuthorById(widget.authorId!);
      _nameController.text = author.name;
      _surnameController.text = author.surname;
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

    setState(() => _isLoading = true);

    final author = AuthorModel(
      id: widget.authorId ?? 0,
      name: _nameController.text.trim(),
      surname: _surnameController.text.trim(),
      fullName: '',
      isActive: true,
    );

    try {
      if (_isEdit) {
        await _authorService.updateAuthor(author);
      } else {
        await _authorService.createAuthor(author);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Yazar güncellendi.' : 'Yazar eklendi.'),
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
    _nameController.dispose();
    _surnameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Yazar Düzenle' : 'Yazar Ekle'),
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
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Ad',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => _requiredValidator(value, 'Ad'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _surnameController,
                      decoration: const InputDecoration(
                        labelText: 'Soyad',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => _requiredValidator(value, 'Soyad'),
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