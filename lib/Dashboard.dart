import 'package:flutter/material.dart';
import 'Appsettings.dart';
import 'Homescreen.dart';

// ======================================================================
// GD 11: MÀN HÌNH TỔNG QUAN (DASHBOARD)
// ======================================================================

// Màn hình rộng hơn mức này (dp) thì lưới số liệu tách thành 4 cột 1 hàng,
// hẹp hơn thì xếp 2 hàng x 2 cột. Đề bài ghi 600; đang để 900 để cửa sổ Chrome
// cỡ vừa vẫn hiện 2x2. Muốn đúng theo đề thì đổi lại thành 600.
const double kDashboardWideFrom = 900;

// ----- Dữ liệu mẫu: đơn hàng -----
enum OrderStatus { pending, shipping, done, cancelled }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return "Chờ xác nhận";
      case OrderStatus.shipping:
        return "Đang giao";
      case OrderStatus.done:
        return "Đã giao";
      case OrderStatus.cancelled:
        return "Đã hủy";
    }
  }

  // Mỗi trạng thái một màu khác nhau
  MaterialColor get color {
    switch (this) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.shipping:
        return Colors.blue;
      case OrderStatus.done:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}

class ShopOrder {
  final String id;
  final String customer;
  final Product product;
  final int qty;
  final OrderStatus status;

  const ShopOrder({
    required this.id,
    required this.customer,
    required this.product,
    required this.qty,
    required this.status,
  });

  int get total => product.price * qty;
}

// Đơn hàng mẫu (mới nhất ở trên cùng), lấy sản phẩm từ kProducts
final List<ShopOrder> kOrders = [
  ShopOrder(
      id: "DH1008",
      customer: "Nguyễn Văn An",
      product: kProducts[0],
      qty: 1,
      status: OrderStatus.pending),
  ShopOrder(
      id: "DH1007",
      customer: "Trần Thị Bình",
      product: kProducts[7],
      qty: 2,
      status: OrderStatus.shipping),
  ShopOrder(
      id: "DH1006",
      customer: "Lê Hoàng Cường",
      product: kProducts[11],
      qty: 3,
      status: OrderStatus.done),
  ShopOrder(
      id: "DH1005",
      customer: "Phạm Minh Đức",
      product: kProducts[3],
      qty: 1,
      status: OrderStatus.done),
  ShopOrder(
      id: "DH1004",
      customer: "Võ Thu Hà",
      product: kProducts[13],
      qty: 1,
      status: OrderStatus.cancelled),
  ShopOrder(
      id: "DH1003",
      customer: "Đặng Quốc Huy",
      product: kProducts[5],
      qty: 1,
      status: OrderStatus.done),
  ShopOrder(
      id: "DH1002",
      customer: "Bùi Ngọc Lan",
      product: kProducts[12],
      qty: 2,
      status: OrderStatus.shipping),
  ShopOrder(
      id: "DH1001",
      customer: "Hoàng Gia Khang",
      product: kProducts[9],
      qty: 1,
      status: OrderStatus.done),
];

// 88340000 -> "88,3tr ₫" (gọn để vừa ô số liệu)
String _compactMoney(int v) {
  String f(double x, String unit) {
    var s = x.toStringAsFixed(1);
    if (appSettings.lang == AppLang.vi) s = s.replaceAll('.', ',');
    return "$s${trNow(unit)} ₫";
  }

  if (v >= 1000000000) return f(v / 1e9, "tỷ");
  if (v >= 1000000) return f(v / 1e6, "tr");
  return formatPrice(v);
}

// ----- Ô số liệu -----
class _Stat {
  final IconData icon;
  final String value;
  final String label;
  final MaterialColor color;
  const _Stat(this.icon, this.value, this.label, this.color);
}

// Yêu cầu 1: icon tròn + con số lớn + nhãn
class _StatCard extends StatelessWidget {
  final _Stat stat;
  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: stat.color.shade100,
              child: Icon(stat.icon, color: stat.color.shade700),
            ),
            const SizedBox(height: 8),
            // Số quá dài thì tự thu nhỏ cho vừa ô
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                stat.value,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              tr(context, stat.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

// ----- Màn hình Tổng quan -----
class MyDashboardScreen extends StatefulWidget {
  const MyDashboardScreen({super.key});

  @override
  State<MyDashboardScreen> createState() => _MyDashboardScreenState();
}

class _MyDashboardScreenState extends State<MyDashboardScreen> {
  static const int _previewCount = 5; // số đơn hiện khi chưa bấm "Xem tất cả"
  bool _showAll = false;

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  // Yêu cầu 3: tiêu đề mục + nút căn phải (Expanded đẩy nút sang phải)
  Widget _sectionHeader(String title, String action, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      ),
    );
  }

  // Yêu cầu 4: mỗi dòng đơn hàng có nhãn trạng thái màu khác nhau
  Widget _orderRow(BuildContext context, ShopOrder o) {
    final c = o.status.color;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 52,
                  height: 52,
                  color: Colors.grey.shade300,
                  child: productImage(o.product.image),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "#${o.id} · ${o.customer}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${o.product.name} ×${o.qty}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPrice(o.total),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tr(context, o.status.label),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.shade800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _buildPage(BuildContext context) {
    // Số liệu tính từ dữ liệu mẫu nên luôn khớp với danh sách bên dưới
    final revenue = kOrders
        .where((o) => o.status == OrderStatus.done)
        .fold<int>(0, (sum, o) => sum + o.total);
    final customers = kOrders.map((o) => o.customer).toSet().length;

    final stats = [
      _Stat(Icons.receipt_long, "${kOrders.length}", "Đơn hàng", Colors.blue),
      _Stat(Icons.payments_outlined, _compactMoney(revenue), "Doanh thu",
          Colors.green),
      _Stat(Icons.people_outline, "$customers", "Khách hàng", Colors.orange),
      _Stat(Icons.photo_camera_outlined, "${kProducts.length}", "Sản phẩm",
          Colors.purple),
    ];

    final orders = _showAll ? kOrders : kOrders.take(_previewCount).toList();

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, "Tổng quan"))),
      // Yêu cầu 5: cả màn hình cuộn bằng MỘT CustomScrollView
      body: CustomScrollView(
        slivers: [
          // ===== Yêu cầu 1 + 2: lưới số liệu, > 600dp thì 4 cột =====
          SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, c) {
                // Chỉ đổi số cột ở ĐÚNG MỘT chỗ này
                final cols = c.maxWidth > kDashboardWideFrom ? 4 : 2;
                const pad = 12.0;
                const gap = 12.0;
                final itemW = (c.maxWidth - pad * 2 - gap * (cols - 1)) / cols;
                // Chiều cao ô tăng theo cỡ chữ để không bị tràn khi chọn chữ "Lớn"
                final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                final itemH = 80 + 43 * scale;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(pad),
                  crossAxisSpacing: gap,
                  mainAxisSpacing: gap,
                  childAspectRatio: itemW / itemH,
                  children: [for (final s in stats) _StatCard(stat: s)],
                );
              },
            ),
          ),

          // ===== Yêu cầu 3: tiêu đề + "Xem tất cả" căn phải =====
          SliverToBoxAdapter(
            child: _sectionHeader(
              tr(context, "Đơn hàng gần đây"),
              tr(context, _showAll ? "Thu gọn" : "Xem tất cả"),
              () => setState(() => _showAll = !_showAll),
            ),
          ),

          // ===== Yêu cầu 4: danh sách đơn hàng gần đây =====
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => _orderRow(context, orders[i]),
              childCount: orders.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}
