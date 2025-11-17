import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serene_app/screens/sign_in_screen.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart'; // Assuming you have this, otherwise remove and use Colors.teal
import 'email_verification_loading_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  final _authService = AuthService();

  // Controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // State variables
  int _currentStep = 0;
  String? _selectedGender;
  String? _selectedProfession;
  bool _acceptedTerms = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _professions = ['Student', 'Working Professional', 'Other'];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_nameController.text.trim().isEmpty) {
        _showMessage('Please enter your name');
        return;
      }
      if (_ageController.text.trim().isEmpty) {
        _showMessage('Please enter your age');
        return;
      }
      final age = int.tryParse(_ageController.text.trim());
      if (age == null || age < 13 || age > 120) {
        _showMessage('Please enter a valid age (13-120)');
        return;
      }
      if (_selectedGender == null) {
        _showMessage('Please select your gender');
        return;
      }
      if (_selectedProfession == null) {
        _showMessage('Please select your profession');
        return;
      }

      setState(() => _currentStep = 1);
      _pageController.animateToPage(1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _previousStep() {
    if (_currentStep == 1) {
      setState(() => _currentStep = 0);
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptedTerms) {
      _showMessage('Please accept the terms and conditions');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authService.registerWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
        int.parse(_ageController.text.trim()),
        _selectedGender!,
        _selectedProfession!,
      );

      if (result['success']) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const EmailVerificationLoadingScreen()),
          );
        }
      } else {
        _showMessage(result['message']);
      }
    } catch (e) {
      _showMessage('An error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Matches Home Screen Background
      backgroundColor: const Color(0xFFFDFDFD),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep == 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: _previousStep,
              )
            : null,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Progress Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Row(
                  children: [
                    Expanded(child: _buildStepIndicator(0)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStepIndicator(1)),
                  ],
                ),
              ),
              
              // Page Content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildPersonalDetailsStep(),
                    _buildAccountDetailsStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step) {
    final isActive = step <= _currentStep;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? Colors.teal : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  // --- STEP 1: PERSONAL DETAILS ---
  Widget _buildPersonalDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Center(
             child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.person_outline, color: Colors.teal, size: 40),
             ),
          ),
          const SizedBox(height: 24),
          Text('Tell us about you', style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text('We personalize your experience based on this.', style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600])),
          const SizedBox(height: 32),

          // Inputs
          _buildLabel("Full Name"),
          _buildInputCard(controller: _nameController, hintText: "Jane Doe", icon: Icons.badge_outlined),
          
          const SizedBox(height: 20),
          _buildLabel("Age"),
          _buildInputCard(controller: _ageController, hintText: "24", icon: Icons.cake_outlined, keyboardType: TextInputType.number),

          const SizedBox(height: 20),
          _buildLabel("Gender"),
          _buildDropdownCard(
            value: _selectedGender,
            hint: "Select Gender",
            icon: Icons.wc,
            items: _genders,
            onChanged: (val) => setState(() => _selectedGender = val),
          ),

          const SizedBox(height: 20),
          _buildLabel("Profession"),
          _buildDropdownCard(
            value: _selectedProfession,
            hint: "Select Profession",
            icon: Icons.work_outline,
            items: _professions,
            onChanged: (val) => setState(() => _selectedProfession = val),
          ),

          const SizedBox(height: 40),
          
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                shadowColor: Colors.teal.withOpacity(0.4),
              ),
              child: Text('Next Step', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 20),
          _buildLoginLink(),
        ],
      ),
    );
  }

  // --- STEP 2: ACCOUNT DETAILS ---
  Widget _buildAccountDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           // Header
          Center(
             child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline, color: Colors.teal, size: 40),
             ),
          ),
          const SizedBox(height: 24),
          Text('Secure your account', style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text('Create your credentials below.', style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600])),
          const SizedBox(height: 32),

          _buildLabel("Email"),
          _buildInputCard(
            controller: _emailController, 
            hintText: "hello@example.com", 
            icon: Icons.email_outlined,
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Please enter your email';
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) return 'Please enter a valid email';
              return null;
            },
          ),

          const SizedBox(height: 20),
          _buildLabel("Password"),
          _buildInputCard(
            controller: _passwordController, 
            hintText: "••••••••", 
            icon: Icons.lock_outline, 
            isPassword: true,
            showVisibilityIcon: true,
            isPasswordVisible: _isPasswordVisible,
            onVisibilityChanged: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
            validator: (val) => (val != null && val.length < 6) ? 'Min 6 characters' : null,
          ),

          const SizedBox(height: 20),
          _buildLabel("Confirm Password"),
          _buildInputCard(
            controller: _confirmPasswordController, 
            hintText: "••••••••", 
            icon: Icons.lock_outline,
            isPassword: true,
            showVisibilityIcon: true,
            isPasswordVisible: _isConfirmPasswordVisible,
            onVisibilityChanged: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
            validator: (val) => (val != _passwordController.text) ? 'Passwords do not match' : null,
          ),

          const SizedBox(height: 24),
          
          // Terms Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Text(
                  'By signing up, you agree to our Terms of Service and Privacy Policy.',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      activeColor: Colors.teal,
                      onChanged: (val) => setState(() => _acceptedTerms = val ?? false),
                    ),
                    const Expanded(child: Text("I accept the terms", style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSignUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                shadowColor: Colors.teal.withOpacity(0.4),
              ),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : Text('Create Account', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 20),
          _buildLoginLink(),
        ],
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87)),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const SignInScreen())),
        child: RichText(
          text: TextSpan(
            text: 'Already have an account? ',
            style: GoogleFonts.poppins(color: Colors.grey[600]),
            children: [
              TextSpan(text: 'Log In', style: GoogleFonts.poppins(color: Colors.teal, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  // Custom Text Input Card
  Widget _buildInputCard({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool showVisibilityIcon = false,
    bool isPasswordVisible = false,
    VoidCallback? onVisibilityChanged,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !isPasswordVisible,
        keyboardType: keyboardType,
        style: GoogleFonts.poppins(color: Colors.black87),
        validator: validator,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
          prefixIcon: Icon(icon, color: Colors.teal),
          suffixIcon: showVisibilityIcon
              ? IconButton(icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey), onPressed: onVisibilityChanged)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  // Custom Dropdown Card
  Widget _buildDropdownCard({
    required String? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.teal),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        hint: Text(hint, style: GoogleFonts.poppins(color: Colors.grey[400])),
        items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: GoogleFonts.poppins(color: Colors.black87)))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}