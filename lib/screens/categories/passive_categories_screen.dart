import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';

class PassiveCategoriesScreen extends StatefulWidget {
  const PassiveCategoriesScreen({super.key});

  @override
  State<PassiveCategoriesScreen> createState() =>
      _PassiveCategoriesScreenState();
}

class _PassiveCategoriesScreenState extends State<PassiveCategoriesScreen> {
  final CategoryService _categoryService = CategoryService();

  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final categories = await _categoryService.getPassiveCategories();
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

  Future<void> _activate(CategoryModel category) async {
    try {
      await _categoryService.activateCategory(category.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori tekrar aktif hale getirildi.')),
      );
      _loadCategories();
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
        title: const Text('Pasif Kategoriler'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _categories.isEmpty
                  ? const Center(child: Text('Pasif kategori bulunamadı.'))
                  : RefreshIndicator(
                      onRefresh: _loadCategories,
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
                              trailing: ElevatedButton(
                                onPressed: () => _activate(category),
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