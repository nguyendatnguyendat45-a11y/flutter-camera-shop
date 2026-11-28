import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

// ======================================================================
// NOTIFIER: giữ danh sách sản phẩm + 3 trạng thái (đang tải / lỗi / có dữ liệu)
// ======================================================================
class ProductNotifier extends ChangeNotifier {
  List<Product> products = [];
  List<String> categories = [];
  String? selectedCategory; // null = "Tất cả"
  String query = ''; // từ khóa đang tìm
  bool isLoading = false;
  String? error;

  // Khuôn chung: bật isLoading -> gọi API -> ghi dữ liệu hoặc lỗi -> tắt isLoading
  Future<void> _run(Future<List<Product>> Function() fetch) async {
    isLoading = true;
    error = null;
    notifyListeners(); // ① Hiện vòng xoay
    try {
      products = await fetch();
      rememberProducts(products);
    } catch (e) {
      error = errorMessage(e); // ② Ghi lại lỗi
    }
    isLoading = false;
    notifyListeners(); // ③ Hiện kết quả
  }

  Future<void> loadProducts() {
    selectedCategory = null;
    query = '';
    return _run(ApiService.getProducts);
  }

  Future<void> search(String keyword) {
    selectedCategory = null;
    query = keyword.trim();
    if (query.isEmpty) return loadProducts();
    return _run(() => ApiService.searchProducts(query));
  }

  Future<void> selectCategory(String slug) {
    selectedCategory = slug;
    query = '';
    return _run(() => ApiService.getProductsByCategory(slug));
  }

  // Kéo để làm mới / bấm "Thử lại": tải lại đúng thứ đang xem
  Future<void> refresh() {
    if (selectedCategory != null) return selectCategory(selectedCategory!);
    if (query.isNotEmpty) return search(query);
    return loadProducts();
  }

  Future<void> loadCategories() async {
    try {
      categories = await ApiService.getCategories();
      notifyListeners();
    } catch (_) {
      // Không tải được danh mục thì chỉ còn chip "Tất cả"
    }
  }
}
