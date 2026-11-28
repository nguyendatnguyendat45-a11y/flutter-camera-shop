import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

// ======================================================================
// TÍCH HỢP API - DUMMYJSON: gọi thử API
// ======================================================================
// Gọi https://dummyjson.com/products và in tên + giá từng sản phẩm
// ra Debug Console. Đổi [limit] để lấy nhiều / ít sản phẩm hơn.
Future<void> goiApi(BuildContext context, {int limit = 5}) async {
  // Lấy messenger trước khi await để không dùng context sau chỗ chờ mạng
  final messenger = ScaffoldMessenger.of(context);
  try {
    final dio = Dio(BaseOptions(baseUrl: 'https://dummyjson.com'));
    final response =
        await dio.get('/products', queryParameters: {'limit': limit});
    final List danhSach = response.data['products'];
    for (final sp in danhSach) {
      // ignore: avoid_print
      print('${sp['title']}: ${sp['price']} USD');
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Đã tải ${danhSach.length} sản phẩm (xem Debug Console)'),
      ),
    );
  } on DioException catch (e) {
    // Tắt mạng / lỗi máy chủ sẽ rơi vào đây
    // ignore: avoid_print
    print('Lỗi gọi API: ${e.type} - ${e.message}');
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text('Lỗi gọi API: ${e.type.name}')),
    );
  }
}

// Nút "Gọi API": đặt vào màn hình nào cũng được, vd: const GoiApiButton()
class GoiApiButton extends StatelessWidget {
  final int limit;
  const GoiApiButton({super.key, this.limit = 5});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => goiApi(context, limit: limit),
      child: const Text('Gọi API'),
    );
  }
}
