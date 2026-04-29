import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/profile_service.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../../../core/network/api_endpoints.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final AuthService _authService = AuthService();
  
  static const _bgColor     = Color(0xFF0D0D1A);
  static const _cardColor   = Color(0xFF12122A);
  static const _fieldColor  = Color(0xFF1A1A35);
  static const _accentBlue  = Color(0xFF4B7BF5);

  UserModel? _user;
  bool _isLoading = true;
  bool _isEditing = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _studentIdCtrl;
  String _editGender = 'Male';
  String _editLevel  = '1';

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _studentIdCtrl = TextEditingController();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final user = await _profileService.getProfile();
      if (mounted) {
        setState(() {
          _user = user;
          _nameCtrl.text = user.fullName;
          _emailCtrl.text = user.universityEmail;
          _studentIdCtrl.text = user.studentId;
          _editGender = user.gender;
          _editLevel = user.academicLevel;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load profile: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _studentIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() => _isLoading = true);
      try {
        final updatedUser = await _profileService.uploadPhoto(File(picked.path));
        setState(() {
          _user = updatedUser;
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Photo updated successfully')),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          // Show the actual error from the server
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
          );
        }
      }
    }
  }

  Future<void> _saveEdit() async {
    setState(() => _isLoading = true);
    try {
      final updatedUser = await _profileService.updateProfile({
        'full_name': _nameCtrl.text.trim(),
        'gender': _editGender,
        'academic_level': _editLevel,
        'student_id': _studentIdCtrl.text.trim(),
      });
      setState(() {
        _user = updatedUser;
        _isEditing = false;
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e')),
        );
      }
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardColor,
        title: const Text('Log Out', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to log out?', style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await _authService.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  String _getPhotoUrl(String? path) {
    if (path == null) return '';
    String cleanPath = path.startsWith('./') ? path.substring(2) : (path.startsWith('/') ? path.substring(1) : path);
    String base = ApiEndpoints.baseUrl.replaceFirst("/api", "");
    if (!base.endsWith('/')) base += '/';
    return '$base$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: _bgColor, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => _isEditing ? _saveEdit() : setState(() => _isEditing = true),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_isEditing ? 'Save' : 'Edit', style: const TextStyle(color: _accentBlue, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 4),
                        Icon(_isEditing ? Icons.check : Icons.edit, color: _accentBlue, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () => _showPickOptions(),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: _accentBlue,
                        key: ValueKey(_user?.profilePhoto), 
                        backgroundImage: _user?.profilePhoto != null 
                            ? NetworkImage(_getPhotoUrl(_user!.profilePhoto)) 
                            : null,
                        child: _user?.profilePhoto == null 
                            ? Text(_user != null && _user!.fullName.isNotEmpty ? _user!.fullName[0].toUpperCase() : '?', style: const TextStyle(fontSize: 32, color: Colors.white)) 
                            : null,
                      ),
                    ),
                    Positioned(bottom: 0, right: 0, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: _accentBlue, shape: BoxShape.circle), child: const Icon(Icons.camera_alt, color: Colors.white, size: 16))),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    _isEditing 
                      ? TextField(
                          controller: _nameCtrl,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(border: InputBorder.none, hintText: 'Full Name', hintStyle: TextStyle(color: Colors.grey)),
                        )
                      : Text(_user?.fullName ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('Level ${_user?.academicLevel} Student', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('ACCOUNT INFO', style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              _infoCard(),
              const SizedBox(height: 40),
              Center(
                child: TextButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  label: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: _cardColor, border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1)))),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(context, '/home'),
              child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.menu, color: Colors.grey[600]), Text('Tasks', style: TextStyle(color: Colors.grey[600], fontSize: 11))]),
            ),
            const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.person, color: _accentBlue), Text('Profile', style: TextStyle(color: _accentBlue, fontSize: 11))]),
          ],
        ),
      ),
    );
  }

  Widget _infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _row('Email', _user?.universityEmail ?? ''),
          const Divider(color: _fieldColor),
          _isEditing 
            ? _editTextField('Student ID', _studentIdCtrl) 
            : _row('Student ID', _user?.studentId ?? ''),
          const Divider(color: _fieldColor),
          _isEditing ? _editGenderDropdown() : _row('Gender', _user?.gender ?? ''),
          const Divider(color: _fieldColor),
          _isEditing ? _editLevelDropdown() : _row('Level', _user?.academicLevel ?? ''),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _editTextField(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          SizedBox(
            width: 150,
            child: TextField(
              controller: ctrl,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(border: InputBorder.none, hintText: 'Enter value', hintStyle: TextStyle(color: Colors.grey, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editGenderDropdown() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Gender', style: TextStyle(color: Colors.grey)),
        DropdownButton<String>(
          value: _editGender,
          dropdownColor: _cardColor,
          underline: const SizedBox(),
          items: ['Male', 'Female'].map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(color: Colors.white)))).toList(),
          onChanged: (v) => setState(() => _editGender = v!),
        ),
      ],
    );
  }

  Widget _editLevelDropdown() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Level', style: TextStyle(color: Colors.grey)),
        DropdownButton<String>(
          value: _editLevel,
          dropdownColor: _cardColor,
          underline: const SizedBox(),
          items: ['1', '2', '3', '4'].map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(color: Colors.white)))).toList(),
          onChanged: (v) => setState(() => _editLevel = v!),
        ),
      ],
    );
  }

  void _showPickOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardColor,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: const Icon(Icons.photo_library, color: Colors.white), title: const Text('Gallery', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); _pickImage(ImageSource.gallery); }),
            ListTile(leading: const Icon(Icons.camera_alt, color: Colors.white), title: const Text('Camera', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); _pickImage(ImageSource.camera); }),
          ],
        ),
      ),
    );
  }
}
