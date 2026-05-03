import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  StreamSubscription<QuerySnapshot>? _taskSubscription;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  TaskProvider() {
    // Tự động lắng nghe trạng thái đăng nhập để tải dữ liệu tương ứng
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        print("Đã đăng nhập: ${user.uid}");
        _startListeningToTasks(user.uid);
      } else {
        print("Đã đăng xuất");
        _stopListeningToTasks();
      }
    });
  }

  // Bắt đầu lắng nghe dữ liệu thời gian thực từ Firebase
  void _startListeningToTasks(String uid) {
    _taskSubscription?.cancel();
    _isLoading = true;
    notifyListeners();

    // Loại bỏ orderBy ở server để tránh lọc mất các bản ghi cũ hoặc lỗi index
    _taskSubscription = _firestore
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .snapshots()
        .listen((snapshot) {
      
      // Chuyển đổi dữ liệu từ Firestore sang Model
      _tasks = snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      // Sắp xếp dữ liệu ngay trên ứng dụng (Mới nhất lên đầu)
      _tasks.sort((a, b) {
        if (a.createdAt == null) return -1; // Đẩy công việc đang tạo lên đầu
        if (b.createdAt == null) return 1;
        return b.createdAt!.compareTo(a.createdAt!);
      });

      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      print("Lỗi Stream: $error");
      _isLoading = false;
      notifyListeners();
    });
  }

  void _stopListeningToTasks() {
    _taskSubscription?.cancel();
    _tasks = [];
    notifyListeners();
  }

  // Thêm công việc
  Future<void> addTask(String title, String description, String time) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .add({
        'title': title,
        'description': description,
        'time': time,
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(), // Sử dụng thời gian server
      });
    } catch (e) {
      print("Lỗi khi thêm: $e");
    }
  }

  // Cập nhật công việc
  Future<void> updateTask(String id, String newTitle, String newDescription, String newTime) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc(id)
          .update({
        'title': newTitle,
        'description': newDescription,
        'time': newTime,
      });
    } catch (e) {
      print("Lỗi khi cập nhật: $e");
    }
  }

  // Xóa công việc
  Future<void> deleteTask(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc(id)
          .delete();
    } catch (e) {
      print("Lỗi khi xóa: $e");
    }
  }

  // Đổi trạng thái hoàn thành
  Future<void> toggleTaskStatus(String id, bool currentStatus) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc(id)
          .update({'isCompleted': !currentStatus});
    } catch (e) {
      print("Lỗi khi đổi trạng thái: $e");
    }
  }

  @override
  void dispose() {
    _taskSubscription?.cancel();
    super.dispose();
  }
}
