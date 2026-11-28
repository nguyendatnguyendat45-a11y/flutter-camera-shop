import 'package:flutter/material.dart';
import 'Appsettings.dart';
import 'Homescreen.dart';

// @@MAN_CHI_TIET  màn hình chi tiết sản phẩm
class MyProductDetailScreen extends StatefulWidget {
  final Product product;
  const MyProductDetailScreen({super.key, required this.product});

  @override
  State<MyProductDetailScreen> createState() => _MyProductDetailScreenState();
}

class _MyProductDetailScreenState extends State<MyProductDetailScreen> {
  static const double _imageHeight = 380; // chiều cao ảnh khi chưa cuộn
  static const double _maxWidth = 600;

  final _scroll = ScrollController();
  final _pageCtrl = PageController();
  int _index = 0; // ảnh đang xem
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    favorites.addListener(_onFavChanged);
  }

  @override
  void dispose() {
    favorites.removeListener(_onFavChanged);
    _scroll.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _onFavChanged() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    final top = MediaQuery.paddingOf(context).top;
    final limit = _imageHeight - kToolbarHeight - top - 10;
    final c = _scroll.hasClients && _scroll.offset > limit;
    if (c != _collapsed) setState(() => _collapsed = c);
  }

  void _snack(String text) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 1)),
    );
  }

  void _doiYeuThich() {
    final name = widget.product.name;
    final wasFav = favorites.contains(name);
    favorites.toggle(name);
    _snack(trNow(wasFav ? "Đã bỏ khỏi yêu thích" : "Đã thêm vào yêu thích"));
  }

  void _themVaoGio() {
    cart.add(widget.product);
    _snack("${trNow("Đã thêm vào giỏ hàng")}: ${widget.product.name}");
  }

  void _muaNgay() {
    cart.add(widget.product);
    homeTab.value = kTabCart; // mở tab Giỏ hàng
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Widget _roundButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: const Color(0xE6FFFFFF),
        elevation: 3,
        shadowColor: Colors.black54,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(
            child: Icon(icon, size: 20, color: color ?? Colors.black87),
          ),
        ),
      ),
    );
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
            size: 18,
            color: Colors.amber,
          ),
      ],
    );
  }

  Widget _perk(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.35)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: kPrimary),
            const SizedBox(height: 4),
            Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    final p = widget.product;
    final isFav = favorites.contains(p.name);
    final images = p.gallery;
    final saved = p.oldPrice - p.price;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: _imageHeight,
                automaticallyImplyLeading: false,
                leading: _roundButton(
                  Icons.arrow_back,
                  () => Navigator.pop(context),
                ),
                actions: [
                  _roundButton(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    _doiYeuThich,
                    color: isFav ? Colors.red : null,
                  ),
                  const SizedBox(width: 4),
                ],
                title: AnimatedOpacity(
                  opacity: _collapsed ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(p.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        controller: _pageCtrl,
                        itemCount: images.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        // Ảnh sản phẩm nền trắng, hiện đủ khung (không bị cắt)
                        itemBuilder: (context, i) => Container(
                          color: Colors.white,
                          padding: const EdgeInsets.only(top: 40, bottom: 28),
                          child: productImage(images[i], fit: BoxFit.contain),
                        ),
                      ),
                      // Dấu chấm chỉ vị trí ảnh đang xem
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          opacity: _collapsed ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < images.length; i++)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: i == _index ? 18 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color:
                                        i == _index ? kPrimary : Colors.black26,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      // Số thứ tự ảnh: 1/3
                      Positioned(
                        right: 12,
                        bottom: 8,
                        child: AnimatedOpacity(
                          opacity: _collapsed ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${_index + 1}/${images.length}",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Danh mục + tình trạng
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: kPrimary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              tr(context, p.category),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: kPrimary,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.check_circle,
                              size: 16, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(
                            tr(context, "Còn hàng"),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.green),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        p.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _stars(p.rating),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              "${p.rating} · ${formatCount(p.reviews)} ${tr(context, "đánh giá")}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Khối giá
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: kAccent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              runSpacing: 4,
                              children: [
                                Text(
                                  formatPrice(p.price),
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: kAccent,
                                  ),
                                ),
                                Text(
                                  formatPrice(p.oldPrice),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade700,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "-${p.discountPercent}%",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${tr(context, "Tiết kiệm")} ${formatPrice(saved)}",
                              style: TextStyle(
                                  fontSize: 13, color: Colors.green.shade700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Cam kết
                      Row(
                        children: [
                          _perk(Icons.verified_outlined,
                              tr(context, "Chính hãng")),
                          const SizedBox(width: 8),
                          _perk(Icons.local_shipping_outlined,
                              tr(context, "Giao toàn quốc")),
                          const SizedBox(width: 8),
                          _perk(Icons.autorenew, tr(context, "Đổi trả 7 ngày")),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 16),

                      Text(
                        tr(context, "Mô tả"),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _ExpandableText(text: p.desc, maxLines: 3),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // ===== Thanh hành động cố định ở đáy (không cuộn, không bị thanh cử chỉ che) =====
      bottomNavigationBar: Material(
        elevation: 8,
        color: Theme.of(context).colorScheme.surface,
        child: SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: [
                    // Nút yêu thích ngay trên thanh hành động
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: BorderSide(
                            color: isFav ? Colors.red : Colors.grey,
                          ),
                        ),
                        onPressed: _doiYeuThich,
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                        ),
                        onPressed: _themVaoGio,
                        child: Text(
                          tr(context, "Thêm vào giỏ"),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              kAccent, // @@MAU_NUT_MUA_NGAY  màu nút Mua ngay
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(46),
                        ),
                        onPressed: _muaNgay,
                        child: Text(
                          tr(context,
                              "Mua ngay"), // @@CHU_MUA_NGAY  chữ trên nút Mua ngay
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================================
// Đoạn mô tả dài: thu gọn còn [maxLines] dòng, có nút "Xem thêm" để mở rộng
// (nút chỉ hiện khi văn bản thật sự dài hơn maxLines)
// ======================================================================
class _ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;
  const _ExpandableText({required this.text, this.maxLines = 3});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 14, height: 1.5);

    return LayoutBuilder(
      builder: (context, c) {
        // Đo xem văn bản có vượt quá maxLines không
        final tp = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.maxLines,
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: c.maxWidth);
        final overflow = tp.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : widget.maxLines,
                overflow:
                    _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
            if (overflow)
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  tr(context, _expanded ? "Thu gọn" : "Xem thêm"),
                ),
              ),
          ],
        );
      },
    );
  }
}
