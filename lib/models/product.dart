// ======================================================================
// MODEL: Product (chuyển JSON của DummyJSON thành đối tượng Dart)
// Quy tắc: JSON chỉ được đọc trong hàm fromJson ở file này.
// ======================================================================
class Product {
  final int id;
  final String name; // title của DummyJSON
  final String category;
  final int price; // giá khách phải trả (đồng) = đã trừ giảm giá
  final int oldPrice; // giá gốc (đồng)
  final double rating; // điểm đánh giá, vd 4.8
  final int reviews; // số lượt đánh giá
  final String image; // thumbnail
  final List<String> extraImages; // ảnh phụ (images của DummyJSON)
  final String description;

  const Product({
    this.id = 0, // dữ liệu mẫu (kProducts) không có id
    required this.name,
    required this.category,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.image,
    this.extraImages = const [],
    this.description = "",
  });

  // DummyJSON trả giá bằng USD. App đang hiển thị bằng đồng (₫) nên quy đổi
  // theo tỉ giá cố định này. Đổi số này nếu muốn tỉ giá khác.
  static const int usdToVnd = 25000;

  // 9.99 USD -> 250000 (làm tròn đến nghìn đồng cho đẹp)
  static int _vnd(double usd) => ((usd * usdToVnd) / 1000).round() * 1000;

  factory Product.fromJson(Map<String, dynamic> json) {
    // price của DummyJSON là giá gốc; giá phải trả = giá gốc giảm discountPercentage %
    final priceUsd = (json['price'] as num).toDouble();
    final discount = (json['discountPercentage'] as num).toDouble();
    final finalUsd = priceUsd * (1 - discount / 100);

    return Product(
      id: json['id'],
      name: json['title'],
      category: json['category'],
      price: _vnd(finalUsd),
      oldPrice: _vnd(priceUsd),
      rating: (json['rating'] as num).toDouble(),
      reviews: (json['reviews'] as List?)?.length ?? 0,
      image: json['thumbnail'],
      extraImages: List<String>.from(json['images'] ?? []),
      description: json['description'] ?? "",
    );
  }

  int get discountPercent => ((1 - price / oldPrice) * 100).round();

  List<String> get gallery =>
      extraImages.isEmpty ? [image, image, image] : [image, ...extraImages];

  String get desc => description.isNotEmpty
      ? description
      : "$name là sản phẩm chính hãng thuộc nhóm $category, bảo hành 12 tháng. "
          "Thiết kế hiện đại, chất lượng hoàn thiện cao, phù hợp cho cả người mới "
          "bắt đầu lẫn nhiếp ảnh gia chuyên nghiệp. Sản phẩm được kiểm tra kỹ "
          "trước khi giao, đi kèm đầy đủ phụ kiện theo hộp của nhà sản xuất. "
          "Hỗ trợ đổi trả trong 7 ngày nếu có lỗi từ nhà sản xuất, giao hàng "
          "toàn quốc.";

  // Hai Product cùng id + tên là cùng một sản phẩm (giỏ hàng / yêu thích cần
  // điều này vì danh sách và chi tiết tạo ra hai đối tượng khác nhau)
  @override
  bool operator ==(Object other) =>
      other is Product && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

// Kho nhớ các sản phẩm đã tải (theo tên) để màn hình Yêu thích dựng lại được
final Map<String, Product> knownProducts = {};

void rememberProducts(Iterable<Product> items) {
  for (final p in items) {
    knownProducts[p.name] = p;
  }
}
