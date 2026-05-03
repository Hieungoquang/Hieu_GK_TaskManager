import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMsg("Vui lòng nhập email của bạn!", true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Yêu cầu Firebase gửi email khôi phục
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      
      if (mounted) {
        _showMsg("Đã gửi link khôi phục! Hãy kiểm tra hộp thư email (cả mục Spam) nhé.", false);
        // Tự động quay lại màn hình đăng nhập sau khi gửi thành công
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Đã xảy ra lỗi!";
      if (e.code == 'user-not-found') {
        errorMessage = "Email này chưa được đăng ký tài khoản!";
      } else if (e.code == 'invalid-email') {
        errorMessage = "Định dạng email không hợp lệ!";
      }
      _showMsg(errorMessage, true);
    } catch (e) {
      _showMsg("Lỗi hệ thống: $e", true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMsg(String msg, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? const Color(0xFFFF4B4B) : const Color(0xFF58CC02),
        content: Text(msg, style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFAFAFAF)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Icon trang trí
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7F7F7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mark_email_read_outlined, size: 80, color: Color(0xFF1CB0F6)),
                ),
                const SizedBox(height: 32),
                Text(
                  "Khôi phục mật khẩu",
                  style: GoogleFonts.nunito(fontSize: 26, fontWeight: FontWeight.w900, color: const Color(0xFF4B4B4B)),
                ),
                const SizedBox(height: 12),
                Text(
                  "Nhập email bạn đã đăng ký tài khoản. Chúng tôi sẽ gửi một đường dẫn để bạn tạo mật khẩu mới.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFAFAFAF)),
                ),
                const SizedBox(height: 40),
                
                // Ô nhập Email
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: "Email của bạn",
                    prefixIcon: const Icon(Icons.email_rounded),
                    filled: true,
                    fillColor: const Color(0xFFF7F7F7),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E5E5), width: 2)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E5E5), width: 2)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF1CB0F6), width: 2)),
                  ),
                ),
                const SizedBox(height: 32),

                // Nút Gửi (Style 3D)
                Container(
                  decoration: BoxDecoration(
                    boxShadow: const [
                      BoxShadow(color: Color(0xFF1899D6), offset: Offset(0, 4)),
                    ],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _resetPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1CB0F6),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      _isLoading ? "ĐANG GỬI..." : "GỬI EMAIL XÁC NHẬN",
                      style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.1),
              child: const Center(child: CircularProgressIndicator(color: Color(0xFF1CB0F6))),
            ),
        ],
      ),
    );
  }
}
