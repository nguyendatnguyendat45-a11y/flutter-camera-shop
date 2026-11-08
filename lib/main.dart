import 'package:flutter/material.dart';
import 'package:flutter_application_nhom3/loginscreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false, // ẩn chữ DEBUG ở góc phải
      home: MyLoginScreen(),
    );
  }
}
