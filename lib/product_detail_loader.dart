import 'package:flutter/material.dart';
import 'Appsettings.dart';
import 'Productdetail.dart';
import 'models/product.dart';
import 'services/api_service.dart';

// ======================================================================
// CHI TIẾT SẢN PHẨM (GD 7): tự gọi API theo id, có đủ 3 trạng thái.
// Tải xong thì hiện màn hình chi tiết sẵn có (MyProductDetailScreen).
// Dữ liệu chỉ dùng ở một màn hình -> StatefulWidget + setState (không cần Notifier).
// ======================================================================
class ProductDetailLoader extends StatefulWidget {
  final int id;
  const ProductDetailLoader({super.key, required this.id});

  @override
  State<ProductDetailLoader> createState() => _ProductDetailLoaderState();
}

class _ProductDetailLoaderState extends State<ProductDetailLoader> {
  Product? product;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load(); // Mở màn hình là tải ngay
  }

  Future<void> _load() async {
    try {
      final p = await ApiService.getProduct(widget.id);
      if (!mounted) return; // Người dùng đã quay lại thì dừng
      rememberProducts([p]);
      setState(() {
        product = p;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = errorMessage(e);
        isLoading = false;
      });
    }
  }

  void _thuLai() {
    setState(() {
      isLoading = true;
      error = null;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    // ③ Có dữ liệu: dùng nguyên màn hình chi tiết đã làm
    if (product != null) return MyProductDetailScreen(product: product!);
    return AppShell(builder: _buildPage);
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, "Sản phẩm"))),
      body: isLoading
          // ① Đang tải
          ? const Center(child: CircularProgressIndicator())
          // ② Lỗi + nút thử lại
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 56, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(tr(context, error ?? ''), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _thuLai,
                      child: Text(tr(context, "Thử lại")),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}