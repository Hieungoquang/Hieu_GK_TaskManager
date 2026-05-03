import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gk_taskmanager/firebase_options.dart';
import 'package:provider/provider.dart';
import 'package:gk_taskmanager/provider/task_provider.dart';
import 'package:gk_taskmanager/screen/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý Công Việc',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: LoginScreen(), // Bắt đầu ở màn hình đăng nhập
    );
  }
}