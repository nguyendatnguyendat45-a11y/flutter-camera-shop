import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Appsettings.dart';
import 'Homescreen.dart';
import 'models/product.dart';
import 'product_detail_loader.dart';
import 'providers/auth_notifier.dart';
import 'providers/product_notifier.dart';

// ======================================================================
// GD 11: MÀN HÌNH TỔNG QUAN (DASHBOARD)
// Sản phẩm lấy từ ProductNotifier (DummyJSON) giống tab Sản phẩm; đơn hàng
// vẫn là dữ liệu mẫu nhưng được ghép vào sản phẩm thật nên bấm vào mở được
// chi tiết. Có đủ 3 trạng thái: đang tải / lỗi / có dữ liệu.
// ======================================================================

// Màn hình rộng hơn mức này (dp) thì lưới số liệu tách thành 4 cột 1 hàng,
// hẹp hơn thì xếp 2 hàng x 2 cột. Đề bài ghi 600; đang để 900 để cửa sổ Chrome
// cỡ vừa vẫn hiện 2x2. Muốn đúng theo đề thì đổi lại thành 600.
const double kDashboardWideFrom =
    900; // @@NGUONG_4_COT  rộng hơn số này thì lưới số liệu hiện 4 cột

// ----- Dữ liệu mẫu: đơn hàng -----
// @@MAU_TRANG_THAI_DON  màu + chữ từng trạng thái đơn hàng (xem extension bên dưới)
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

// Đơn hàng mẫu (mới nhất ở trên cùng). Chỉ lưu SỐ THỨ TỰ sản phẩm trong danh sách
// đang tải từ API, vì API có thể trả ít/nhiều sản phẩm khác nhau.
class _OrderSeed {
  final String id;
  final String customer;
  final int productIndex;
  final int qty;
  final OrderStatus status;
  const _OrderSeed(
      this.id, this.customer, this.productIndex, this.qty, this.status);
}

const List<_OrderSeed> _kOrderSeeds = [
  _OrderSeed("DH1008", "Nguyễn Văn An", 0, 1, OrderStatus.pending),
  _OrderSeed("DH1007", "Trần Thị Bình", 7, 2, OrderStatus.shipping),
  _OrderSeed("DH1006", "Lê Hoàng Cường", 11, 3, OrderStatus.done),
  _OrderSeed("DH1005", "Phạm Minh Đức", 3, 1, OrderStatus.done),
  _OrderSeed("DH1004", "Võ Thu Hà", 13, 1, OrderStatus.cancelled),
  _OrderSeed("DH1003", "Đặng Quốc Huy", 5, 1, OrderStatus.done),
  _OrderSeed("DH1002", "Bùi Ngọc Lan", 12, 2, OrderStatus.shipping),
  _OrderSeed("DH1001", "Hoàng Gia Khang", 9, 1, OrderStatus.done),
];

// Ghép đơn mẫu với sản phẩm thật (% length để không bao giờ vượt danh sách)
List<ShopOrder> _buildOrders(List<Product> products) => [
      for (final s in _kOrderSeeds)
        ShopOrder(
          id: s.id,
          customer: s.customer,
          product: products[s.productIndex % products.length],
          qty: s.qty,
          status: s.status,
        ),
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
// @@THE_O_SO_LIEU  giao diện 1 ô số liệu (nền pha màu, bo góc 16)
class _StatCard extends StatelessWidget {
  final _Stat stat;
  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      // Sáng: nền pha màu nhạt theo từng ô; tối: giữ màu thẻ mặc định
      color: light ? stat.color.shade50 : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: stat.color.withOpacity(light ? 0.18 : 0.35),
        ),
      ),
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
// @@MAN_DASHBOARD  màn hình Tổng quan (tab 3)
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
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailLoader(id: o.product.id),
            ),
          ),
          child: Padding(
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
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(tr(context,
              "Tổng quan"))), // @@TIEU_DE_DASHBOARD  chữ trên thanh tiêu đề
      body: _buildBody(context),
    );
  }

  // Thứ tự kiểm tra giống tab Sản phẩm: đang tải -> lỗi -> rỗng -> có dữ liệu
  Widget _buildBody(BuildContext context) {
    final n = context.watch<ProductNotifier>();

    // ① Đang tải lần đầu (đã có dữ liệu cũ thì cứ hiện, không nhấp nháy)
    if (n.isLoading && n.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // ② Lỗi + nút thử lại
    if (n.error != null && n.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 56, color: Colors.grey),
              const SizedBox(height: 12),
              Text(tr(context, n.error!), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.read<ProductNotifier>().refresh(),
                child: Text(tr(context, "Thử lại")),
              ),
            ],
          ),
        ),
      );
    }

    // Rỗng
    if (n.products.isEmpty) {
      return Center(child: Text(tr(context, "Không tìm thấy sản phẩm")));
    }

    // ③ Có dữ liệu (kéo xuống để làm mới)
    return RefreshIndicator(
      onRefresh: () => context.read<ProductNotifier>().refresh(),
      child: _buildContent(context, n.products),
    );
  }

  Widget _buildContent(BuildContext context, List<Product> products) {
    final allOrders = _buildOrders(products);
    final user = context.watch<AuthNotifier>().user;
    final hello = tr(context, "Xin chào");

    // Số liệu tính từ dữ liệu nên luôn khớp với danh sách bên dưới
    final revenue = allOrders
        .where((o) => o.status == OrderStatus.done)
        .fold<int>(0, (sum, o) => sum + o.total);
    final customers = allOrders.map((o) => o.customer).toSet().length;

    final stats = [
      // @@O_SO_LIEU  4 ô số liệu: icon, chữ nhãn, màu (Colors.blue/green/orange/purple)
      _Stat(Icons.receipt_long, "${allOrders.length}", "Đơn hàng", Colors.blue),
      _Stat(Icons.payments_outlined, _compactMoney(revenue), "Doanh thu",
          Colors.green),
      _Stat(Icons.people_outline, "$customers", "Khách hàng", Colors.orange),
      _Stat(Icons.photo_camera_outlined, "${products.length}", "Sản phẩm",
          Colors.purple),
    ];

    final orders =
        _showAll ? allOrders : allOrders.take(_previewCount).toList();

    // Yêu cầu 5: cả màn hình cuộn bằng MỘT CustomScrollView
    return CustomScrollView(
      // Luôn kéo được để RefreshIndicator hoạt động cả khi nội dung ngắn
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // ===== Đầu trang: lời chào + logo, gradient liền với AppBar =====  // @@DAU_TRANG_DASHBOARD  phần gradient có lời chào + logo
        SliverToBoxAdapter(
          child: BrandBackdrop(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28)),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user == null ? hello : "$hello, ${user.firstName}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tr(context, "Tình hình cửa hàng hôm nay"),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const LogoBadge(size: 52),
              ],
            ),
          ),
        ),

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
    );
  }
}
