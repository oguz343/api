import 'package:flutter/material.dart';
import '../../models/member_model.dart';
import '../../services/member_service.dart';

class MemberFormScreen extends StatefulWidget {
  final int? memberId;

  const MemberFormScreen({super.key, this.memberId});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final MemberService _memberService = MemberService();

  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _tcController = TextEditingController();
  final _schoolNumberController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _selectedClass;
  String? _selectedSection;

  bool _isLoading = false;
  bool _isEdit = false;

  final List<String> _classes = [
    '4', '5', '6', '7', '8', '9', '10', '11', '12'
  ];

  final List<String> _sections = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'
  ];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.memberId != null;
    if (_isEdit) {
      _loadMember();
    }
  }

  Future<void> _loadMember() async {
    setState(() => _isLoading = true);

    try {
      final member = await _memberService.getMemberById(widget.memberId!);

      _nameController.text = member.name;
      _surnameController.text = member.surname;
      _tcController.text = member.tc;
      _schoolNumberController.text = member.schoolNumber;
      _phoneController.text = member.phoneNumber;

      final parts = member.className.split('/');
      _selectedClass = parts.isNotEmpty ? parts[0] : null;
      _selectedSection = parts.length > 1 ? parts[1] : null;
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

    if (_selectedClass == null || _selectedSection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sınıf ve şube seçmelisin.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final member = MemberModel(
      id: widget.memberId ?? 0,
      name: _nameController.text.trim(),
      surname: _surnameController.text.trim(),
      fullName: '',
      tc: _tcController.text.trim(),
      schoolNumber: _schoolNumberController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      className: '$_selectedClass/$_selectedSection',
      isActive: true,
    );

    try {
      if (_isEdit) {
        await _memberService.updateMember(member);
      } else {
        await _memberService.createMember(member);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Üye güncellendi.' : 'Üye eklendi.'),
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
    _tcController.dispose();
    _schoolNumberController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Üye Düzenle' : 'Üye Ekle'),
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _tcController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'TC',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => _requiredValidator(value, 'TC'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _schoolNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Okul Numarası',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _requiredValidator(value, 'Okul numarası'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Telefon',
                        hintText: '(5xx) xxx xx xx',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _requiredValidator(value, 'Telefon'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedClass,
                      decoration: const InputDecoration(
                        labelText: 'Sınıf',
                        border: OutlineInputBorder(),
                      ),
                      items: _classes
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text('$e. Sınıf'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedClass = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSection,
                      decoration: const InputDecoration(
                        labelText: 'Şube',
                        border: OutlineInputBorder(),
                      ),
                      items: _sections
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedSection = value);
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