import 'package:flutter/material.dart';
import 'package:flutter_application_nhom3/loginscreen.dart';
import 'package:provider/provider.dart';
import 'providers/auth_notifier.dart';
import 'providers/product_notifier.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // Mở app là bắt đầu tải sản phẩm + danh mục ngay (lazy: false)
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => ProductNotifier()
            ..loadProducts()
            ..loadCategories(),
        ),
        ChangeNotifierProvider(create: (_) => AuthNotifier()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false, // ẩn chữ DEBUG ở góc phải
      title:
          "Camera Shop", // @@TEN_APP_HE_THONG  tên app ở màn hình đa nhiệm / tab trình duyệt
      home:
          MyLoginScreen(), // @@MAN_DAU_TIEN  màn hình hiện đầu tiên khi mở app
    );
  }
}
