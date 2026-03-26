import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';
import 'category_form_screen.dart';
import 'passive_categories_screen.dart';

class CategoriesListScreen extends StatefulWidget {
  const CategoriesListScreen({super.key});

  @override
  State<CategoriesListScreen> createState() => _CategoriesListScreenState();
}

class _CategoriesListScreenState extends State<CategoriesListScreen> {
  final CategoryService _categoryService = CategoryService();
  final TextEditingController _searchController = TextEditingController();

  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String _error = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories({String? search}) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final categories =
          await _categoryService.getActiveCategories(searchTerm: search);
      setState(() {
        _categories = categories;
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
      _loadCategories(search: value);
    });
  }

  Future<void> _goToCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
    );
    _loadCategories(search: _searchController.text);
  }

  Future<void> _goToEdit(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoryFormScreen(categoryId: id)),
    );
    _loadCategories(search: _searchController.text);
  }

  Future<void> _passiveCategory(CategoryModel category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pasife Al'),
        content: Text('${category.categoryName} pasife alınsın mı?'),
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
      await _categoryService.passiveCategory(category.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori pasife alındı.')),
      );
      _loadCategories(search: _searchController.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _goToPassiveCategories() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PassiveCategoriesScreen()),
    );
    _loadCategories(search: _searchController.text);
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
        title: const Text('Kategoriler'),
        actions: [
          IconButton(
            onPressed: _goToPassiveCategories,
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
                hintText: 'Kategori ara...',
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
                    : _categories.isEmpty
                        ? const Center(child: Text('Kategori bulunamadı.'))
                        : RefreshIndicator(
                            onRefresh: () => _loadCategories(
                              search: _searchController.text,
                            ),
                            child: ListView.builder(
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                final category = _categories[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    title: Text(category.categoryName),
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _goToEdit(category.id);
                                        } else if (value == 'passive') {
                                          _passiveCategory(category);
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