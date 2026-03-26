import 'package:flutter/material.dart';
import '../authors/authors_list_screen.dart';
import '../books/books_list_screen.dart';
import '../borrows/borrows_list_screen.dart';
import '../categories/categories_list_screen.dart';
import '../members/members_list_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = const [
    DashboardScreen(),
    MembersListScreen(),
    BooksListScreen(),
    BorrowsListScreen(),
    AuthorsListScreen(),
    CategoriesListScreen(),
  ];

  late final List<String> _titles = const [
    'Panel',
    'Üyeler',
    'Kitaplar',
    'Ödünçler',
    'Yazarlar',
    'Kategoriler',
  ];

  void _changeIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDashboard = _selectedIndex == 0;

    return Scaffold(
      appBar: isDashboard
          ? null
          : AppBar(
              title: Text(_titles[_selectedIndex]),
              centerTitle: false,
            ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.local_library_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Kütüphane Uygulaması',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Modern yönetim paneli',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    _DrawerItem(
                      icon: Icons.dashboard_rounded,
                      title: 'Panel',
                      selected: _selectedIndex == 0,
                      onTap: () => _changeIndex(0),
                    ),
                    _DrawerItem(
                      icon: Icons.people_alt_rounded,
                      title: 'Üyeler',
                      selected: _selectedIndex == 1,
                      onTap: () => _changeIndex(1),
                    ),
                    _DrawerItem(
                      icon: Icons.menu_book_rounded,
                      title: 'Kitaplar',
                      selected: _selectedIndex == 2,
                      onTap: () => _changeIndex(2),
                    ),
                    _DrawerItem(
                      icon: Icons.swap_horiz_rounded,
                      title: 'Ödünçler',
                      selected: _selectedIndex == 3,
                      onTap: () => _changeIndex(3),
                    ),
                    _DrawerItem(
                      icon: Icons.edit_note_rounded,
                      title: 'Yazarlar',
                      selected: _selectedIndex == 4,
                      onTap: () => _changeIndex(4),
                    ),
                    _DrawerItem(
                      icon: Icons.category_rounded,
                      title: 'Kategoriler',
                      selected: _selectedIndex == 5,
                      onTap: () => _changeIndex(5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: _pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        height: 74,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Panel',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_alt_rounded),
            label: 'Üyeler',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Kitaplar',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz_rounded),
            label: 'Ödünç',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_outlined),
            selectedIcon: Icon(Icons.edit_note_rounded),
            label: 'Yazar',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category_rounded),
            label: 'Kategori',
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: selected
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: Icon(
            icon,
            color: selected ? theme.colorScheme.primary : null,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? theme.colorScheme.primary : null,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}