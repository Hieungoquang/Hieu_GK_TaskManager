import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import '../provider/task_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _nameController = TextEditingController();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? '959436539444-437r0ojecmmrrspovrkb9vvgvspgu6tg.apps.googleusercontent.com' : null,
  );

  User? user;
  bool _isLoading = false;
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    user = _auth.currentUser;
    if (user != null) {
      _nameController.text = user!.displayName ?? '';
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      _showMsg("Lỗi khi chọn ảnh: $e", true);
    }
  }

  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _showMsg("Tên không được để trống!", true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? photoUrl = user!.photoURL;

      // 1. Upload ảnh lên Firebase Storage nếu có chọn ảnh mới
      if (_imageFile != null) {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('user_avatars')
            .child('${user!.uid}.jpg');

        // Thực hiện upload
        await storageRef.putFile(_imageFile!);
        // Lấy link ảnh sau khi upload thành công
        photoUrl = await storageRef.getDownloadURL();
      }

      // 2. Cập nhật thông tin vào Firebase Auth
      await user!.updateDisplayName(_nameController.text.trim());
      if (photoUrl != null) {
        await user!.updatePhotoURL(photoUrl);
      }

      // 3. Reload và cập nhật lại giao diện
      await user!.reload();
      setState(() {
        user = _auth.currentUser;
        _imageFile = null; // Xóa file tạm sau khi đã upload xong
      });

      _showMsg("Cập nhật hồ sơ thành công!", false);
    } catch (e) {
      print("Lỗi upload: $e");
      _showMsg("Lỗi: Hãy đảm bảo bạn đã bật 'Storage' trong Firebase Console và sửa 'Rules'.", true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Đăng xuất?", style: GoogleFonts.nunito(fontWeight: FontWeight.w900)),
        content: Text("Bạn có chắc chắn muốn thoát khỏi tài khoản này không?",
            style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("HỦY", style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _signOut();
            },
            child: Text("ĐĂNG XUẤT", style: GoogleFonts.nunito(fontWeight: FontWeight.w900, color: const Color(0xFFFF4B4B))),
          ),
        ],
      ),
    );
  }

  void _signOut() async {
    setState(() => _isLoading = true);
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      _showMsg("Lỗi khi đăng xuất: $e", true);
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final tasks = taskProvider.tasks;
    final completedCount = tasks.where((t) => t.isCompleted).length;
    final pendingCount = tasks.length - completedCount;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4B4B4B)),
        title: Text("Hồ sơ cá nhân", style: GoogleFonts.nunito(color: const Color(0xFF4B4B4B), fontWeight: FontWeight.w900)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1CB0F6)))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
              child: Column(
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 32),
                  _buildStatisticsSection(completedCount, pendingCount),
                  const SizedBox(height: 32),
                  _buildAccountSettings(),
                  const SizedBox(height: 40),
                  _buildLogoutButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    ImageProvider? avatarImage;
    if (_imageFile != null) {
      avatarImage = FileImage(_imageFile!);
    } else if (user?.photoURL != null && user!.photoURL!.isNotEmpty) {
      avatarImage = NetworkImage(user!.photoURL!);
    }

    return Column(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE5E5E5), width: 4),
                ),
                child: CircleAvatar(
                  radius: 65,
                  backgroundColor: const Color(0xFFF7F7F7),
                  backgroundImage: avatarImage,
                  child: avatarImage == null
                      ? const Icon(Icons.person_rounded, size: 70, color: Color(0xFFAFAFAF))
                      : null,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1CB0F6),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user?.displayName ?? "Chưa đặt tên",
          style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w900, color: const Color(0xFF4B4B4B)),
        ),
        Text(
          user?.email ?? "",
          style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFAFAFAF)),
        ),
      ],
    );
  }

  Widget _buildStatisticsSection(int completed, int pending) {
    int total = completed + pending;
    double completedPct = total == 0 ? 0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("THỐNG KÊ CÔNG VIỆC",
              style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800, color: const Color(0xFFAFAFAF), letterSpacing: 1.5)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 12,
                      color: const Color(0xFFE5E5E5),
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: completedPct,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      color: const Color(0xFF58CC02),
                    ),
                  ),
                  Text("${(completedPct * 100).toInt()}%",
                      style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF4B4B4B))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatItem("Hoàn thành", completed, const Color(0xFF58CC02)),
                  const SizedBox(height: 12),
                  _buildStatItem("Chưa làm", pending, const Color(0xFFFF4B4B)),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFAFAFAF))),
            Text("$count công việc", style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF4B4B4B))),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("CÀI ĐẶT TÀI KHOẢN",
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800, color: const Color(0xFFAFAFAF), letterSpacing: 1.5)),
        const SizedBox(height: 12),
        TextField(
          controller: _nameController,
          style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            labelText: "Họ và tên",
            prefixIcon: const Icon(Icons.person_outline_rounded),
            filled: true,
            fillColor: const Color(0xFFF7F7F7),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E5E5), width: 2)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E5E5), width: 2)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF1CB0F6), width: 2)),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            boxShadow: const [
              BoxShadow(color: Color(0xFF1899D6), offset: Offset(0, 4)),
            ],
            borderRadius: BorderRadius.circular(16),
          ),
          child: ElevatedButton(
            onPressed: _updateProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1CB0F6),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text("LƯU THÔNG TIN", style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return OutlinedButton(
      onPressed: _showLogoutDialog,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFFFF4B4B), width: 2),
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text("ĐĂNG XUẤT", style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFFFF4B4B))),
    );
  }
}
