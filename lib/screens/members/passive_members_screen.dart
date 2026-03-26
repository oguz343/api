import 'package:flutter/material.dart';
import '../../models/member_model.dart';
import '../../services/member_service.dart';

class PassiveMembersScreen extends StatefulWidget {
  const PassiveMembersScreen({super.key});

  @override
  State<PassiveMembersScreen> createState() => _PassiveMembersScreenState();
}

class _PassiveMembersScreenState extends State<PassiveMembersScreen> {
  final MemberService _memberService = MemberService();

  List<MemberModel> _members = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final members = await _memberService.getPassiveMembers();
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

  Future<void> _activate(MemberModel member) async {
    try {
      await _memberService.activateMember(member.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Üye tekrar aktif hale getirildi.')),
      );
      _loadMembers();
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
        title: const Text('Pasif Üyeler'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _members.isEmpty
                  ? const Center(child: Text('Pasif üye bulunamadı.'))
                  : RefreshIndicator(
                      onRefresh: _loadMembers,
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
                                '${member.schoolNumber} • ${member.className}',
                              ),
                              trailing: ElevatedButton(
                                onPressed: () => _activate(member),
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