import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _fullNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _studentIdFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  String? _selectedGender;
  int? _selectedLevel;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  static const _bg = Color(0xFF0D1117);
  static const _fieldBg = Color(0xFF1A1F2B);
  static const _fieldBorder = Color(0xFF2A3142);
  static const _primary = Color(0xFF4A90D9);
  static const _textWhite = Color(0xFFFFFFFF);
  static const _textGrey = Color(0xFF8B949E);
  static const _hint = Color(0xFF6B7280);
  static const _label = Color(0xFF9CA3AF);
  static const _link = Color(0xFF58A6FF);
  static const _errorRed = Color(0xFFFF6B6B);
  static const _successGreen = Color(0xFF2EA043);
  static const _genderSelected = Color(0xFF1C3A5C);
  static const _genderBorder = Color(0xFF4A90D9);

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _studentIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameFocus.dispose();
    _emailFocus.dispose();
    _studentIdFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'University email is required';
    final regex = RegExp(r'^\d+@stud\.fci-cu.edu.eg$');
    if (!regex.hasMatch(value.trim())) return 'Format: studentID@stud.fci-cu.edu.eg';
    return null;
  }

  String? _validateStudentId(String? value) {
    if (value == null || value.trim().isEmpty) return 'Student ID is required';
    if (!RegExp(r'^\d+$').hasMatch(value.trim())) return 'Student ID must be numbers';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Min 8 characters';
    if (!RegExp(r'\d').hasMatch(value)) return 'Must contain at least one number';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Confirm password is required';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;
    if (_selectedGender == null) {
      _showSnackbar('Please select your gender', isError: true);
      return;
    }
    if (_selectedLevel == null) {
      _showSnackbar('Please select your academic level', isError: true);
      return;
    }

    final emailId = _emailController.text.trim().split('@').first;
    final studentId = _studentIdController.text.trim();

    if (emailId != studentId) {
      _showSnackbar('Student ID must match email ID', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authService.signup(
        fullName: _fullNameController.text.trim(),
        gender: _selectedGender!,
        email: _emailController.text.trim(),
        studentId: _studentIdController.text.trim(),
        academicLevel: _selectedLevel.toString(),
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
      );

      if (result['success']) {
        _showSnackbar('Signup Success', isError: false);
        if (mounted) Navigator.pushReplacementNamed(context, '/home');
      } else {
        _showSnackbar(result['message'] ?? 'Signup failed', isError: true);
      }
    } catch (e) {
      _showSnackbar('Connection error. Is the server running?', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? _errorRed : _successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String hint, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _hint, fontSize: 15),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _fieldBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _fieldBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Row(children: [Icon(Icons.arrow_back, color: _link, size: 18), SizedBox(width: 6), Text('Back to login', style: TextStyle(color: _link))]),
                ),
                const SizedBox(height: 20),
                const Text('Create Account', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: _textWhite)),
                const SizedBox(height: 20),
                
                const Text('FULL NAME', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _fullNameController,
                  focusNode: _fullNameFocus,
                  style: const TextStyle(color: _textWhite),
                  decoration: _buildInputDecoration(hint: 'Ahmed Mohamed'),
                  validator: _validateFullName,
                ),
                
                const SizedBox(height: 20),
                const Text('GENDER', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedGender = 'Male'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _selectedGender == 'Male' ? _genderSelected : _fieldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _selectedGender == 'Male' ? _genderBorder : _fieldBorder),
                          ),
                          child: const Center(child: Text('Male', style: TextStyle(color: _textWhite))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedGender = 'Female'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _selectedGender == 'Female' ? _genderSelected : _fieldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _selectedGender == 'Female' ? _genderBorder : _fieldBorder),
                          ),
                          child: const Center(child: Text('Female', style: TextStyle(color: _textWhite))),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                const Text('UNIVERSITY EMAIL', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  style: const TextStyle(color: _textWhite),
                  decoration: _buildInputDecoration(hint: '20201234@stud.fci-cu.edu.eg'),
                  validator: _validateEmail,
                ),

                const SizedBox(height: 20),
                const Text('STUDENT ID', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _studentIdController,
                  focusNode: _studentIdFocus,
                  style: const TextStyle(color: _textWhite),
                  decoration: _buildInputDecoration(hint: '20201234'),
                  validator: _validateStudentId,
                ),

                const SizedBox(height: 20),
                const Text('ACADEMIC LEVEL', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedLevel,
                  dropdownColor: _fieldBg,
                  style: const TextStyle(color: _textWhite),
                  decoration: _buildInputDecoration(hint: 'Select Level'),
                  items: [1, 2, 3, 4].map((l) => DropdownMenuItem(value: l, child: Text('Level $l'))).toList(),
                  onChanged: (v) => setState(() => _selectedLevel = v),
                ),

                const SizedBox(height: 20),
                const Text('PASSWORD', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  obscureText: _obscurePassword,
                  style: const TextStyle(color: _textWhite),
                  decoration: _buildInputDecoration(
                    hint: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: _hint),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: _validatePassword,
                ),

                const SizedBox(height: 20),
                const Text('CONFIRM PASSWORD', style: TextStyle(color: _label, fontSize: 12)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  focusNode: _confirmPasswordFocus,
                  obscureText: _obscureConfirm,
                  style: const TextStyle(color: _textWhite),
                  decoration: _buildInputDecoration(
                    hint: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: _hint),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  validator: _validateConfirmPassword,
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignup,
                    style: ElevatedButton.styleFrom(backgroundColor: _primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('SIGN UP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}