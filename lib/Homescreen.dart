import 'dart:async';
import 'package:flutter/material.dart';
import 'Appsettings.dart';
import 'loginscreen.dart';
import 'Productdetail.dart';
import 'Dashboard.dart';
import 'api.dart';
import 'package:provider/provider.dart';
import 'models/product.dart';
import 'providers/auth_notifier.dart';
import 'providers/product_notifier.dart';
import 'product_detail_loader.dart';

export 'models/product.dart'; // Product nay nằm ở models/product.dart

// @@MAN_CHINH  khung chứa 4 tab + thanh tab phía dưới
class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

final ValueNotifier<int> homeTab = ValueNotifier<int>(0);

class _MyHomeScreenState extends State<MyHomeScreen> {
  @override
  void initState() {
    super.initState();
    homeTab.value = 0;
    homeTab.addListener(_onTabChanged);
  }

  int _lastTab = 0;

  void _onTabChanged() {
    if (homeTab.value == kTabCart) {
      homeTab.value = _lastTab; // giữ nguyên tab đang đứng
      _moGioHang();
      return;
    }
    _lastTab = homeTab.value;
    setState(() {});
  }

  void _moGioHang() {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyCartScreen()),
    );
  }

  @override
  void dispose() {
    homeTab.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: homeTab.value,
        children: [
          MyProductListScreen(),
          MyFavoriteScreen(),
          MyDashboardScreen(),
          MySettingScreen(),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        // @@THANH_TAB_DUOI  thanh 4 tab phía dưới (màu: @@MAU_NAVBAR_SANG)
        listenable: favorites,
        builder: (context, _) {
          return NavigationBar(
            selectedIndex: homeTab.value,
            onDestinationSelected: (i) => homeTab.value = i,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.photo_camera_outlined),
                selectedIcon: const Icon(Icons.photo_camera),
                label: tr(context, "Sản phẩm"), // @@TEN_TAB_SAN_PHAM  chữ tab 1
              ),
              NavigationDestination(
                icon: Badge(
                  label: Text("${favorites.count}"),
                  isLabelVisible: favorites.count > 0,
                  child: const Icon(Icons.favorite_border),
                ),
                selectedIcon: Badge(
                  label: Text("${favorites.count}"),
                  isLabelVisible: favorites.count > 0,
                  child: const Icon(Icons.favorite),
                ),
                label:
                    tr(context, "Yêu thích"), // @@TEN_TAB_YEU_THICH  chữ tab 2
              ),
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard),
                label:
                    tr(context, "Tổng quan"), // @@TEN_TAB_TONG_QUAN  chữ tab 3
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: tr(context, "Cài đặt"), // @@TEN_TAB_CAI_DAT  chữ tab 4
              ),
            ],
          );
        },
      ),
    );
  }
}

// ======================================================================
// GIỎ HÀNG (GD 8) - dùng chung cho tab Sản phẩm và tab Giỏ hàng
// ======================================================================
class CartModel extends ChangeNotifier {
  static const int freeShipFrom =
      500000; // từ mức này trở lên: miễn phí vận chuyển
  static const int shippingFee = 30000; // phí vận chuyển khi chưa đủ mức

  final Map<Product, int> items = {}; // sản phẩm -> số lượng

  int get count => items.values.fold(0, (a, b) => a + b);

  // Tạm tính (chưa gồm phí vận chuyển)
  int get subtotal =>
      items.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  // Phí vận chuyển: giỏ rỗng hoặc đơn >= 500.000 đ thì miễn phí
  int get shipping =>
      (items.isEmpty || subtotal >= freeShipFrom) ? 0 : shippingFee;

  // Tổng cộng = tạm tính + phí vận chuyển
  int get total => subtotal + shipping;

  void add(Product p) {
    items[p] = (items[p] ?? 0) + 1;
    notifyListeners();
  }

  // Giảm 1; về 0 thì xóa sản phẩm khỏi giỏ
  void decrease(Product p) {
    final n = (items[p] ?? 0) - 1;
    if (n <= 0) {
      items.remove(p);
    } else {
      items[p] = n;
    }
    notifyListeners();
  }

  void remove(Product p) {
    items.remove(p);
    notifyListeners();
  }

  // Hoàn tác xóa: đưa sản phẩm về đúng vị trí cũ với số lượng cũ
  void restore(Product p, int qty, int index) {
    final entries = items.entries.toList();
    entries.insert(index.clamp(0, entries.length), MapEntry(p, qty));
    items
      ..clear()
      ..addEntries(entries);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

final CartModel cart = CartModel();
// Giỏ hàng không còn là tab: gán homeTab.value = kTabCart sẽ MỞ màn hình giỏ hàng
// (nhờ vậy nút giỏ trên AppBar và các màn hình khác vẫn dùng như cũ)
const int kTabCart = 99;

class FavoritesModel extends ChangeNotifier {
  final Set<String> names = {}; // tên các sản phẩm đã thích

  bool contains(String name) => names.contains(name);
  int get count => names.length;
  List<Product> get products => [
        for (final n in names)
          if (knownProducts[n] != null) knownProducts[n]!,
      ];

  void toggle(String name) {
    names.contains(name) ? names.remove(name) : names.add(name);
    notifyListeners();
  }

  void remove(String name) {
    names.remove(name);
    notifyListeners();
  }

  void clear() {
    names.clear();
    notifyListeners();
  }
}

final FavoritesModel favorites = FavoritesModel();

// @@MAN_YEU_THICH  màn hình yêu thích
class MyFavoriteScreen extends StatelessWidget {
  const MyFavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, "Yêu thích")),
        actions: [
          ListenableBuilder(
            listenable: favorites,
            builder: (context, _) => favorites.count == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: favorites.clear,
                    child: Text(
                      tr(context, "Xóa tất cả"),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          final items = favorites.products;
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_border,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(tr(context, "Chưa có sản phẩm yêu thích"),
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    tr(context, "Chạm vào biểu tượng trái tim để lưu sản phẩm"),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final p = items[i];
              return Card(
                margin: EdgeInsets.zero,
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailLoader(id: p.id),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 84,
                            height: 84,
                            color: Colors.grey.shade300,
                            child: productImage(p.image),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(
                                formatPrice(p.price),
                                style: const TextStyle(
                                  color: kAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 14, color: Colors.amber),
                                  const SizedBox(width: 2),
                                  Text("${p.rating}",
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600])),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              tooltip: tr(context, "Bỏ yêu thích"),
                              icon:
                                  const Icon(Icons.favorite, color: Colors.red),
                              onPressed: () => favorites.remove(p.name),
                            ),
                            IconButton(
                              tooltip: tr(context, "Thêm vào giỏ"),
                              icon: const Icon(Icons.add_shopping_cart,
                                  color: kPrimary),
                              onPressed: () {
                                cart.add(p);
                                final m = ScaffoldMessenger.of(context);
                                m.clearSnackBars();
                                m.showSnackBar(SnackBar(
                                  content: Text(
                                      "${trNow("Đã thêm vào giỏ hàng")}: ${p.name}"),
                                  duration: const Duration(seconds: 1),
                                ));
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// @@MAN_GIO_HANG  màn hình giỏ hàng
class MyCartScreen extends StatelessWidget {
  const MyCartScreen({super.key});

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    // Bọc cả Scaffold để tiêu đề "Giỏ hàng (n)" cũng cập nhật theo giỏ
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final empty = cart.items.isEmpty;
        return Scaffold(
          appBar: AppBar(
            title: Text(empty
                ? tr(context, "Giỏ hàng")
                : "${tr(context, "Giỏ hàng")} (${cart.count})"),
          ),
          body: empty ? _buildEmpty(context) : _buildCart(context),
        );
      },
    );
  }

  // ===== Yêu cầu 5: giỏ rỗng -> màn hình trống + nút "Tiếp tục mua sắm" =====
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shopping_cart_outlined,
              size: 72, color: Colors.grey),
          const SizedBox(height: 12),
          Text(tr(context, "Giỏ hàng trống"),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            tr(context, "Hãy thêm sản phẩm ở mục Sản phẩm"),
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            onPressed: () {
              // về trang chủ, tab Sản phẩm
              Navigator.popUntil(context, (r) => r.isFirst);
              homeTab.value = 0;
            },
            child: Text(tr(context, "Tiếp tục mua sắm")),
          ),
        ],
      ),
    );
  }

  Widget _buildCart(BuildContext context) {
    final entries = cart.items.entries.toList();
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final p = entries[i].key;
              final qty = entries[i].value;
              // ===== Yêu cầu 3: vuốt sang trái để xóa, nền đỏ + icon thùng rác =====
              return Dismissible(
                key: ValueKey(p.name),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors
                      .red, // @@NEN_VUOT_XOA  nền đỏ khi vuốt xóa sản phẩm trong giỏ
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.white, size: 28),
                ),
                onDismissed: (_) => _xoaNhanh(context, p, qty, i),
                // Nền đặc để không lộ màu đỏ phía sau khi chưa vuốt
                child: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRow(context, p, qty),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        _buildSummary(context),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: Colors.white,
              ),
              // @@NUT_THANH_TOAN  nút Thanh toán trong giỏ (màu: backgroundColor ngay phía trên)
              onPressed: () => _thanhToan(context),
              child: Text(tr(context, "Thanh toán"),
                  style: const TextStyle(fontSize: 16)),
            ),
          ),
        ),
      ],
    );
  }

  // ===== Yêu cầu 1: ảnh nhỏ + tên 2 dòng + đơn giá + bộ chọn số lượng =====
  Widget _buildRow(BuildContext context, Product p, int qty) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 76,
              height: 76,
              color: Colors.grey.shade300,
              child: productImage(p.image), // dùng được cả ảnh mạng lẫn asset
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, height: 1.25),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatPrice(p.price),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: kAccent,
                          ),
                        ),
                      ),
                    ),
                    _buildQtyPicker(context, p, qty),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== Yêu cầu 2: bộ chọn số lượng (về 0 thì xóa khỏi giỏ) =====
  Widget _buildQtyPicker(BuildContext context, Product p, int qty) {
    Widget btn(IconData icon, VoidCallback onTap) => IconButton(
          icon: Icon(icon, size: 18),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          onPressed: onTap,
        );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove, () => cart.decrease(p)),
          SizedBox(
            width: 26,
            child: Center(
              child: Text("$qty",
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
          btn(Icons.add, () => cart.add(p)),
        ],
      ),
    );
  }

  // ===== Yêu cầu 4: bảng tính tiền tự cập nhật, từ 500.000 đ miễn phí vận chuyển =====
  Widget _buildSummary(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget line(String label, String value,
        {bool bold = false, Color? valueColor}) {
      final style = TextStyle(
        fontSize: bold ? 17 : 14,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text(label, style: style),
            const Spacer(),
            Text(value, style: style.copyWith(color: valueColor)),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          line(tr(context, "Tạm tính"), formatPrice(cart.subtotal)),
          line(
            tr(context, "Phí vận chuyển"),
            cart.shipping == 0
                ? tr(context, "Miễn phí")
                : formatPrice(cart.shipping),
            valueColor: cart.shipping == 0 ? Colors.green : null,
          ),
          if (cart.shipping > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${tr(context, "Mua thêm")} "
                "${formatPrice(CartModel.freeShipFrom - cart.subtotal)} "
                "${tr(context, "để được miễn phí vận chuyển")}",
                style: const TextStyle(fontSize: 12, color: kAccent),
              ),
            ),
          const Divider(height: 16),
          line(tr(context, "Tổng cộng"), formatPrice(cart.total), bold: true),
        ],
      ),
    );
  }

  // Xóa nhanh bằng vuốt: có SnackBar "Hoàn tác"
  void _xoaNhanh(BuildContext context, Product p, int qty, int index) {
    cart.remove(p);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text("${trNow("Đã xóa")}: ${p.name}"),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: trNow("Hoàn tác"),
          onPressed: () => cart.restore(p, qty, index),
        ),
      ),
    );
  }

  Future<void> _thanhToan(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, "Xác nhận thanh toán")),
        content: Text("${tr(ctx, "Tổng cộng")}: ${formatPrice(cart.total)}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, "Hủy")),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(ctx, "Xác nhận")),
          ),
        ],
      ),
    );
    if (ok == true) {
      cart.clear();
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(content: Text(trNow("Đặt hàng thành công"))),
      );
    }
  }
}

String formatPrice(int price) {
  final digits = price.toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return "${buf.toString()} ₫";
}

String formatCount(int n) {
  if (n < 1000) return "$n";
  return "${(n / 1000).toStringAsFixed(1)}k";
}

Widget productImage(String path, {BoxFit fit = BoxFit.cover}) {
  Widget placeholder(_, __, ___) => const Center(
        child: Icon(Icons.photo_camera_outlined, size: 40, color: Colors.grey),
      );
  if (path.startsWith("http")) {
    return Image.network(path, fit: fit, errorBuilder: placeholder);
  }
  return Image.asset(path, fit: fit, errorBuilder: placeholder);
}

// @@THE_SAN_PHAM  thẻ sản phẩm: ảnh, nhãn giảm giá, giá, nút thêm giỏ
class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onAdd;

  const ProductCard({super.key, required this.product, this.onAdd});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  @override
  void initState() {
    super.initState();
    favorites.addListener(_onFavChanged);
  }

  void _onFavChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    favorites.removeListener(_onFavChanged);
    super.dispose();
  }

  Future<void> _moChiTiet() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailLoader(id: widget.product.id),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _stars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star
                : (rating >= i - 0.5 ? Icons.star_half : Icons.star_border),
            size: 14,
            color: Colors.amber,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isFav = favorites.contains(p.name);
    final nameHeight = MediaQuery.textScalerOf(context).scale(14 * 1.25 * 2);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: _moChiTiet,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: dark
                        ? const Color(0xFF262626)
                        : Colors.grey
                            .shade100, // @@NEN_ANH_SP  màu nền phía sau ảnh sản phẩm
                    child: productImage(p.image),
                  ),
                  // Nhãn giảm giá dạng dải cam dính mép trái  // @@NHAN_GIAM_GIA  dải cam "-xx%" (màu: kAccentGradient)
                  Positioned(
                    top: 12,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
                      decoration: const BoxDecoration(
                        gradient: kAccentGradient,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      child: Text(
                        "-${p.discountPercent}%",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  // Nút yêu thích  // @@NUT_YEU_THICH  nút trái tim trên ảnh
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white,
                      elevation: 2,
                      shadowColor: Colors.black38,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => favorites.toggle(p.name),
                        child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: isFav ? Colors.red : Colors.black54,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Nút thêm vào giỏ: tròn, nổi ở góc dưới ảnh  // @@NUT_THEM_GIO  nút tròn xanh góc dưới ảnh (màu: color: kPrimary)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Tooltip(
                      message: tr(context, "Thêm vào giỏ"),
                      child: Material(
                        color: kPrimary,
                        elevation: 4,
                        shadowColor: kPrimary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: widget.onAdd,
                          child: const Padding(
                            padding: EdgeInsets.all(9),
                            child: Icon(Icons.add_shopping_cart,
                                size: 20, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: nameHeight,
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _stars(p.rating),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          "${p.rating} (${formatCount(p.reviews)})",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(fontSize: 11, color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatPrice(p.price),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kAccent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formatPrice(p.oldPrice),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const List<Product> kProducts = [
  Product(
      name: "Sony Alpha A7 IV Mirrorless Full-frame (Body)",
      category: "Máy ảnh",
      price: 47490000,
      oldPrice: 54990000,
      rating: 4.9,
      reviews: 1800,
      image:
          "https://vjshop.vn/_next/image?url=https%3A%2F%2Fcdn.vjshop.vn%2Fmay-anh%2Fmirrorless%2Fsony%2Fsony-alpha-a7-mark-iv%2Fsony-alpha-a7m4-500x500.jpg&w=384&q=75"),
  Product(
      name: "Canon EOS R6 Mark II Body",
      category: "Máy ảnh",
      price: 56990000,
      oldPrice: 65990000,
      rating: 4.9,
      reviews: 1300,
      image:
          "https://product.hstatic.net/1000340975/product/zoom_h8_81695c70188a41ef87e3a7c07f63726d_grande.jpg"),
  Product(
      name: "Nikon Z6 III Body",
      category: "Máy ảnh",
      price: 54990000,
      oldPrice: 62990000,
      rating: 4.8,
      reviews: 640,
      image:
          "https://product.hstatic.net/1000340975/product/z6_3_5995a8b2d0e64c5c8d09f59d7196e77c.jpg"),
  Product(
      name: "Fujifilm X-T5 Body Silver",
      category: "Máy ảnh",
      price: 42990000,
      oldPrice: 49990000,
      rating: 4.8,
      reviews: 920,
      image:
          "https://bizweb.dktcdn.net/thumb/grande/100/369/815/products/may-anh-fujifilm-x-t5-chinh-hang-silver.jpg?v=1780765567707"),
  Product(
      name: "Sony ZV-E10 II Vlog Kit 16-50mm",
      category: "Máy ảnh",
      price: 24990000,
      oldPrice: 29990000,
      rating: 4.7,
      reviews: 2100,
      image:
          "https://bizweb.dktcdn.net/thumb/grande/100/369/815/products/1-b28e32b7-8282-4af6-ab94-7e66714149f9.jpg?v=1780740704253"),
  Product(
      name: "Canon EOS R50 Kit RF-S 18-45mm",
      category: "Máy ảnh",
      price: 17990000,
      oldPrice: 21990000,
      rating: 4.6,
      reviews: 1500,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTFAuAb4naJ_uch-lgYVSOiJ3k3Wklqqof-zf8JXlK4grj6ynDkJtP14AY&s=10"),
  Product(
      name: "Sony FE 24-70mm f/2.8 GM II",
      category: "Lens",
      price: 42990000,
      oldPrice: 48990000,
      rating: 4.9,
      reviews: 780,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTp5ZrdKTi9MpmLmpcWzzglbL1tL0NC_GlzhFlx1Mbr6w&s=10"),
  Product(
      name: "Canon RF 50mm f/1.8 STM",
      category: "Lens",
      price: 4590000,
      oldPrice: 5290000,
      rating: 4.8,
      reviews: 3600,
      image:
          "https://vjshop.vn/_next/image?url=https%3A%2F%2Fcdn.vjshop.vn%2Fong-kinh%2Fmirrorless%2Fcanon%2Fcanon-rf-50mm-f18%2Fcanon-rf-50mm-f18-stm-2-500x500.jpg&w=384&q=75"),
  Product(
      name: "Sigma 35mm f/1.4 DG DN Art cho Sony E",
      category: "Lens",
      price: 18990000,
      oldPrice: 22990000,
      rating: 4.8,
      reviews: 950,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRI0S1gzhF9eEUVtgv4O4EGgA7efdM6QyT5lxUkHpj6pII8UtxZCYJAQmUO&s=10"),
  Product(
      name: "Nikkor Z 24-120mm f/4 S",
      category: "Lens",
      price: 23990000,
      oldPrice: 27990000,
      rating: 4.7,
      reviews: 410,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRBPrNoequxZfVXrTirBEr2beQIagbiGe8JAmJ8crNj5A&s=10"),
  Product(
      name: "Fujinon XF 56mm f/1.2 R WR",
      category: "Lens",
      price: 23490000,
      oldPrice: 27490000,
      rating: 4.8,
      reviews: 520,
      image:
          "https://vjshop.vn/_next/image?url=https%3A%2F%2Fcdn.vjshop.vn%2Fong-kinh%2Fmirrorless%2Ffujifilm%2Ffujifilm-xf-56mm-f12-r-wr%2Ffujifilm-xf-56mm-f12-r-wr-500x500.jpeg&w=384&q=75"),
  Product(
      name: "Thẻ nhớ SanDisk Extreme Pro SD 128GB",
      category: "Phụ kiện",
      price: 1290000,
      oldPrice: 1690000,
      rating: 4.8,
      reviews: 5200,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTo_6doLe7qGjnkfeUlwwyRAV00M83cuA7y3PRfN6wUw-4kdb5GkEy1OEl9&s=10"),
  Product(
      name: "Pin Sony NP-FZ100 chính hãng",
      category: "Phụ kiện",
      price: 1990000,
      oldPrice: 2490000,
      rating: 4.7,
      reviews: 1700,
      image:
          "https://vjshop.vn/_next/image?url=https%3A%2F%2Fcdn.vjshop.vn%2Fphu-kien-nhiep-anh%2Fpin-sac%2Fpin%2Fpin-sony-np-fz100-lithium-ion%2Fsony-np-fz100-500x500.jpg&w=384&q=75"),
  Product(
      name: "Chân máy Manfrotto Befree Advanced",
      category: "Phụ kiện",
      price: 4890000,
      oldPrice: 5990000,
      rating: 4.7,
      reviews: 860,
      image:
          "https://cdn.hstatic.net/products/200001063950/f8068ef2-20bb-46c6-a5f0-74f84bfab1eb_31944ac18f834b4987d16f2cf8ee9d41_grande.jpg"),
  Product(
      name: "Đèn flash Godox V1 cho Sony",
      category: "Phụ kiện",
      price: 6490000,
      oldPrice: 7990000,
      rating: 4.8,
      reviews: 730,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSuEQ0sUTeKSSbs2iBI8_kVETqLYCAu8EjMTkLprDAGMY86A6ZGP_K9o1M&s=10"),
  Product(
      name: "Túi máy ảnh Lowepro ProTactic 450 AW II",
      category: "Phụ kiện",
      price: 4290000,
      oldPrice: 5290000,
      rating: 4.6,
      reviews: 380,
      image:
          "https://product.hstatic.net/1000340975/product/upload_045ebb894de14034abcff751e9d1f0a5_master.jpg"),
];

// ======================================================================
// DANH SÁCH SẢN PHẨM (GD 6) - dữ liệu thật từ DummyJSON qua ProductNotifier
// ======================================================================
// @@MAN_SAN_PHAM  màn hình danh sách sản phẩm (tab 1)
class MyProductListScreen extends StatefulWidget {
  const MyProductListScreen({super.key});

  @override
  State<MyProductListScreen> createState() => _MyProductListScreenState();
}

class _MyProductListScreenState extends State<MyProductListScreen> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _themVaoGio(Product p) {
    cart.add(p);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text("${trNow("Đã thêm vào giỏ hàng")}: ${p.name}"),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // "beauty" -> "Beauty", "mobile-accessories" -> "Mobile accessories"
  String _tenDanhMuc(String slug) {
    final s = slug.replaceAll('-', ' ');
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
            "Camera Shop"), // @@TEN_APP  chữ trên thanh tiêu đề màn Sản phẩm
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _searchFocus.requestFocus(),
          ),
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) => IconButton(
              icon: Badge(
                label: Text("${cart.count}"),
                isLabelVisible: cart.count > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              onPressed: () => homeTab.value = kTabCart,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Dải gradient liền với AppBar, ô tìm kiếm trắng nổi lên trên  // @@DAI_TIM_KIEM  dải gradient chứa ô tìm kiếm
          Container(
            decoration: const BoxDecoration(
              gradient: kBrandGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: _buildSearchBox(context),
          ),
          _buildChips(context),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  OutlineInputBorder _pill(BorderSide side) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: side,
      );

  // Tìm kiếm: bấm nút tìm trên bàn phím thì gọi API
  Widget _buildSearchBox(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      child: TextField(
        controller: _searchCtrl,
        focusNode: _searchFocus,
        textInputAction: TextInputAction.search,
        onChanged: (_) => setState(() {}),
        onSubmitted: (text) => context.read<ProductNotifier>().search(text),
        decoration: InputDecoration(
          hintText: tr(context, "Tìm máy ảnh, lens, phụ kiện..."),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchCtrl.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {});
                    context.read<ProductNotifier>().loadProducts();
                  },
                ),
          filled: true,
          // @@NEN_O_TIM_KIEM  màu nền ô tìm kiếm (tối / sáng)
          fillColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1A1A1A)
              : Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          // Theme có viền riêng cho từng trạng thái nên phải đặt đủ ba chỗ
          border: _pill(BorderSide.none),
          enabledBorder: _pill(BorderSide.none),
          focusedBorder: _pill(const BorderSide(color: kAccent, width: 2)),
        ),
      ),
    );
  }

  // Hàng chip danh mục (lấy từ API), chạm chip thì lọc theo danh mục
  Widget _buildChips(BuildContext context) {
    final n = context.watch<ProductNotifier>();
    final chips = <MapEntry<String?, String>>[
      MapEntry(null, tr(context, "Tất cả")),
      for (final c in n.categories) MapEntry(c, _tenDanhMuc(c)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final c in chips)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(c.value),
                selected: n.selectedCategory == c.key,
                showCheckmark: false,
                selectedColor:
                    kPrimary, // @@MAU_CHIP_CHON  màu chip danh mục đang được chọn
                labelStyle: TextStyle(
                  color: n.selectedCategory == c.key ? Colors.white : null,
                ),
                onSelected: (_) {
                  _searchCtrl.clear();
                  setState(() {});
                  final notifier = context.read<ProductNotifier>();
                  c.key == null
                      ? notifier.loadProducts()
                      : notifier.selectCategory(c.key!);
                },
              ),
            ),
        ],
      ),
    );
  }

  // Thứ tự kiểm tra: đang tải -> lỗi -> rỗng -> có dữ liệu
  Widget _buildBody(BuildContext context) {
    final n = context.watch<ProductNotifier>();

    // ① Đang tải
    if (n.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // ② Lỗi + nút thử lại
    if (n.error != null) {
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
      child: LayoutBuilder(
        builder: (context, c) {
          // Màn hình nhỏ: 2 cột. Màn hình rộng / xoay ngang: thêm cột để thẻ không bị quá to
          final cols =
              c.maxWidth < 600 ? 2 : (c.maxWidth ~/ 220).clamp(3, 6).toInt();
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: n.products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio:
                  0.64, // nút thêm giỏ đã nổi trên ảnh nên thẻ thấp hơn  // @@TI_LE_THE_SP  số nhỏ hơn = thẻ cao hơn
            ),
            itemBuilder: (context, i) => ProductCard(
              product: n.products[i],
              onAdd: () => _themVaoGio(n.products[i]),
            ),
          );
        },
      ),
    );
  }
}

// @@THE_HO_SO  thẻ thông tin người dùng
class MyProfileCard extends StatelessWidget {
  final String name;
  final String job;
  final String avatarUrl;
  const MyProfileCard({
    super.key,
    this.name = "Nguyễn Đạt",
    this.job = "Sinh viên Công nghệ thông tin",
    this.avatarUrl = 'https://picsum.photos/id/1005/300/300',
  });

  Widget _buildStat(String value, String label, double w) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: w * 0.05, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: w * 0.01),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: w * 0.032, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Card(
            elevation: 2,
            clipBehavior: Clip.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final coverH = w * 0.33;
                final r = w * 0.14;
                final border = r * 0.12;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Container(
                            height: coverH,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.grey, // hiện tạm khi ảnh đang tải
                              image: DecorationImage(
                                image: NetworkImage(
                                  'https://picsum.photos/id/1015/800/400',
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -r,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: CircleAvatar(
                              radius: r,
                              backgroundColor: Colors.white, // viền trắng
                              child: CircleAvatar(
                                radius: r - border,
                                backgroundImage: NetworkImage(avatarUrl),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r + w * 0.04),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: w * 0.055,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: w * 0.01),
                    Text(
                      tr(context, job),
                      style: TextStyle(
                        fontSize: w * 0.036,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: w * 0.04),
                    const Divider(height: 1),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: w * 0.035),
                      child: Row(
                        children: [
                          _buildStat("128", tr(context, "Bài viết"), w),
                          _buildStat("2.4K", tr(context, "Người theo dõi"), w),
                          _buildStat("356", tr(context, "Đang theo dõi"), w),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: EdgeInsets.all(w * 0.04),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimary,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {},
                              child: Text(tr(context, "Theo dõi")),
                            ),
                          ),
                          SizedBox(width: w * 0.03),
                          Expanded(
                            flex: 2,
                            child: OutlinedButton(
                              onPressed: () {},
                              child: Text(tr(context, "Nhắn tin")),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// @@MAN_HO_SO  màn hình hồ sơ cá nhân
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    final user = context.watch<AuthNotifier>().user;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, "Hồ sơ cá nhân"))),
      body: user == null
          ? Center(child: Text(tr(context, "Bạn chưa đăng nhập")))
          : SingleChildScrollView(
              child: MyProfileCard(
                name: user.fullName,
                job: user.email,
                avatarUrl: user.image,
              ),
            ),
    );
  }
}

// @@MAN_CAI_DAT  màn hình cài đặt (tab 4)
class MySettingScreen extends StatefulWidget {
  const MySettingScreen({super.key});

  @override
  State<MySettingScreen> createState() => _MySettingScreenState();
}

class _MySettingScreenState extends State<MySettingScreen> {
  bool _notify = true;
  bool _remember = true;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _henGioThongBao();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _henGioThongBao() {
    _timer?.cancel();
    if (!_notify) return;
    _timer = Timer(const Duration(seconds: 3), _hienThongBao);
  }

  void _hienThongBao() {
    if (!mounted || !_notify) return;
    final messenger = ScaffoldMessenger.of(context);
    final iconColor = appSettings.darkMode ? Colors.black : Colors.white;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            Icon(Icons.notifications_active, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(trNow(
                  "Bạn có thông báo mới: Chào mừng bạn đến với ứng dụng!")),
            ),
          ],
        ),
      ),
    );
  }

  void _doiThongBao(bool v) {
    setState(() => _notify = v);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(trNow(v ? "Đã bật thông báo" : "Đã tắt thông báo")),
        duration: const Duration(seconds: 2),
      ),
    );
    _henGioThongBao();
  }

  Widget _header(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Future<void> _chonGiaTri({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              for (final o in options)
                ListTile(
                  title: Text(tr(ctx, o)),
                  trailing: o == current
                      ? const Icon(Icons.check, color: kPrimary)
                      : null,
                  onTap: () => Navigator.pop(ctx, o),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) {
      onSelected(picked);
      setState(() {});
    }
  }

  Future<void> _dangXuat() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, "Đăng xuất")),
        content: Text(tr(ctx, "Bạn có chắc chắn muốn đăng xuất không?")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false), // Hủy
            child: Text(tr(ctx, "Hủy")),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), // Đồng ý
            child: Text(tr(ctx, "Đăng xuất"),
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      context.read<AuthNotifier>().logout(); // gỡ token + xóa người dùng
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MyLoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, "Cài đặt"))),
      body: ListView(
        children: [
          // ===== Nhóm 1: SwitchListTile =====
          _header(tr(context, "Tài khoản")),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(tr(context, "Nhận thông báo")),
            value: _notify,
            onChanged: _doiThongBao,
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(tr(context, "Chế độ tối")),
            value: appSettings.darkMode,
            onChanged: appSettings.setDark, // đổi nền đen / chữ trắng toàn app
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // mục cuối nhóm: không có Divider
          SwitchListTile(
            secondary: const Icon(Icons.login),
            title: Text(tr(context, "Nhớ đăng nhập")),
            value: _remember,
            onChanged: (v) => setState(() => _remember = v),
          ),

          _header(tr(context, "Ứng dụng")),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(tr(context, "Hồ sơ cá nhân")),
            subtitle: Text(context.watch<AuthNotifier>().user?.fullName ?? ''),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyProfileScreen()),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(tr(context, "Ngôn ngữ")),
            subtitle: Text(appSettings.langName),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chonGiaTri(
              title: trNow("Chọn ngôn ngữ"),
              options: kLangNames.values.toList(),
              current: appSettings.langName,
              onSelected: appSettings.setLangByName,
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.text_fields),
            title: Text(tr(context, "Cỡ chữ")),
            subtitle: Text(tr(context, appSettings.fontSize)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chonGiaTri(
              title: trNow("Chọn cỡ chữ"),
              options: const ["Nhỏ", "Vừa", "Lớn"],
              current: appSettings.fontSize,
              onSelected: (v) => appSettings.setFontSize(v),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(tr(context, "Về ứng dụng")),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chonGiaTri(
              title: trNow("Về ứng dụng"),
              options: const ["Phiên bản 1.0.0", "Nhóm 3 - Flutter"],
              current: "",
              onSelected: (_) {},
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: const GoiApiButton(),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: _dangXuat,
              child: Text(tr(context, "Đăng xuất")),
            ),
          ),
        ],
      ),
    );
  }
}
