import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController(); // Thêm controller cho tên
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void _register() async {
    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String confirm = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showError("Vui lòng nhập đầy đủ thông tin!");
      return;
    }
    if (password != confirm) {
      _showError("Mật khẩu xác nhận không khớp!");
      return;
    }

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      
      // Cập nhật tên người dùng (displayName) vào Firebase Auth
      await userCredential.user?.updateDisplayName(name);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF58CC02),
          content: Text('Đăng ký thành công! Hãy đăng nhập.',
              style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
        ),
      );
      Navigator.pop(context); // Quay lại trang đăng nhập
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? "Lỗi đăng ký");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: const Color(0xFFFF4B4B), content: Text(message, style: GoogleFonts.nunito(fontWeight: FontWeight.bold))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, iconTheme: IconThemeData(color: Color(0xFFAFAFAF))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text("Tạo hồ sơ", style: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF4B4B4B))),
            const SizedBox(height: 32),
            _buildField(_nameController, "Họ và tên của bạn", Icons.person_rounded), // Ô nhập tên mới
            const SizedBox(height: 16),
            _buildField(_emailController, "Email", Icons.email_rounded),
            const SizedBox(height: 16),
            _buildField(_passwordController, "Mật khẩu", Icons.lock_rounded, isPass: true),
            const SizedBox(height: 16),
            _buildField(_confirmPasswordController, "Xác nhận mật khẩu", Icons.lock_clock_rounded, isPass: true),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _register,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1CB0F6),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text("TẠO TÀI KHOẢN", style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, IconData icon, {bool isPass = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPass,
      style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(color: Color(0xFFAFAFAF)),
        prefixIcon: Icon(icon, color: Color(0xFFAFAFAF)),
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Color(0xFFE5E5E5), width: 2)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Color(0xFFE5E5E5), width: 2)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Color(0xFF1CB0F6), width: 2)),
      ),
    );
  }
}