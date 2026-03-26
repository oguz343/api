import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/member_model.dart';
import '../../services/member_service.dart';
import 'member_form_screen.dart';
import 'passive_members_screen.dart';

class MembersListScreen extends StatefulWidget {
  const MembersListScreen({super.key});

  @override
  State<MembersListScreen> createState() => _MembersListScreenState();
}

class _MembersListScreenState extends State<MembersListScreen> {
  final MemberService _memberService = MemberService();
  final TextEditingController _searchController = TextEditingController();

  List<MemberModel> _members = [];
  bool _isLoading = true;
  String _error = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers({String? search}) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final members = await _memberService.getActiveMembers(searchTerm: search);
      setState(() {
        _members = members;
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
      _loadMembers(search: value);
    });
  }

  Future<void> _goToCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MemberFormScreen()),
    );
    _loadMembers(search: _searchController.text);
  }

  Future<void> _goToEdit(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MemberFormScreen(memberId: id)),
    );
    _loadMembers(search: _searchController.text);
  }

  Future<void> _passiveMember(MemberModel member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pasife Al'),
        content: Text('${member.fullName} pasife alınsın mı?'),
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
      await _memberService.passiveMember(member.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Üye pasife alındı.')),
      );
      _loadMembers(search: _searchController.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _goToPassiveMembers() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PassiveMembersScreen()),
    );
    _loadMembers(search: _searchController.text);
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
        title: const Text('Üyeler'),
        actions: [
          IconButton(
            onPressed: _goToPassiveMembers,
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
                hintText: 'Üye ara...',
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
                    : _members.isEmpty
                        ? const Center(child: Text('Üye bulunamadı.'))
                        : RefreshIndicator(
                            onRefresh: () => _loadMembers(
                              search: _searchController.text,
                            ),
                            child: ListView.builder(
                              itemCount: _members.length,
                              itemBuilder: (context, index) {
                                final member = _members[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    title: Text(member.fullName),
                                    subtitle: Text(
                                      '${member.schoolNumber} • ${member.className}\n${member.phoneNumber}',
                                    ),
                                    isThreeLine: true,
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _goToEdit(member.id);
                                        } else if (value == 'passive') {
                                          _passiveMember(member);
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