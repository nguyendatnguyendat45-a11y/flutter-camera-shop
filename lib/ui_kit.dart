import 'package:flutter/material.dart';

// ======================================================================
// BẢNG TRA NHANH: Ctrl+F (trong file) hoặc Ctrl+Shift+F (toàn dự án) gõ "@@"
// để xem tất cả chỗ có thể sửa. Gõ cả tên thẻ để nhảy tới đúng chỗ.
//
//  ĐỔI MÀU
//   @@MAU_CHINH            màu xanh chính (nút, chip)        -> ui_kit.dart
//   @@MAU_PHU              màu cam (giá, giảm giá, Mua ngay) -> ui_kit.dart
//   @@MAU_APPBAR           màu thanh tiêu đề (chế độ sáng)   -> ui_kit.dart
//   @@GRADIENT_NEN         nền gradient đăng nhập/dashboard  -> ui_kit.dart
//   @@NEN_SANG / @@NEN_TOI màu nền màn hình sáng / tối       -> Appsettings.dart
//   @@MAU_THE_SANG/_TOI    màu thẻ (card)                    -> Appsettings.dart
//   @@MAU_NAVBAR_SANG/_TOI thanh tab phía dưới               -> Appsettings.dart
//   @@MAU_APPBAR_SANG/_TOI thanh tiêu đề theo chế độ         -> Appsettings.dart
//   @@NEN_ANH_SP           nền sau ảnh sản phẩm              -> Homescreen.dart
//   @@MAU_GIA              màu chữ giá                       -> Homescreen.dart
//   @@MAU_O_SO_LIEU        màu 4 ô số liệu dashboard         -> Dashboard.dart
//
//  ĐỔI CHỮ
//   @@TEN_APP              chữ "Camera Shop" (login, AppBar) -> loginscreen / Homescreen
//   @@KHAU_HIEU            câu giới thiệu ở màn đăng nhập    -> loginscreen.dart
//   @@TEN_TAB_*            tên 4 tab phía dưới               -> Homescreen.dart
//   @@TIEU_DE_*            tiêu đề AppBar từng màn hình      -> nhiều file
//   @@TU_DIEN_DICH         bảng dịch 5 ngôn ngữ              -> Appsettings.dart
//   (đổi một câu chữ: Ctrl+Shift+F gõ nguyên câu tiếng Việt đó, sửa ở chỗ dùng
//    tr(context, "...") VÀ ở @@TU_DIEN_DICH để bản dịch không bị mất)
//
//  ĐỔI KÍCH THƯỚC / KIỂU
//   @@CHU_TIEU_DE_APPBAR   cỡ + độ đậm chữ tiêu đề           -> Appsettings.dart
//   @@CO_CHU_*             hệ số cỡ chữ Nhỏ / Vừa / Lớn      -> Appsettings.dart
//   @@THE_SAN_PHAM         bo góc, đổ bóng thẻ sản phẩm      -> Homescreen.dart
//   @@TI_LE_THE_SP         độ cao/rộng thẻ sản phẩm          -> Homescreen.dart
//   @@O_NHAP_LIEU          kiểu mọi ô nhập liệu              -> Appsettings.dart
//
//  TÌM NHANH MÀN HÌNH
//   @@MAN_DANG_NHAP, @@MAN_DANG_KY, @@MAN_QUEN_MAT_KHAU, @@MAN_SAN_PHAM,
//   @@MAN_YEU_THICH, @@MAN_GIO_HANG, @@MAN_DASHBOARD, @@MAN_CAI_DAT,
//   @@MAN_HO_SO, @@MAN_CHI_TIET, @@MAN_CHINH (khung 4 tab)
// ======================================================================

// ======================================================================
// UI KIT: bảng màu + vài widget thương hiệu dùng chung cho cả ứng dụng.
// Muốn đổi "tính cách" của app chỉ cần sửa ở đây.
// ======================================================================

const Color kNavy = Color(
    0xFF121C3B); // xanh đêm: thanh tiêu đề, đầu trang  // @@MAU_APPBAR  màu thanh tiêu đề + màu đầu của gradient
const Color kPrimary = Color(
    0xFF2F5BEA); // xanh chính: nút, chip, điểm nhấn  // @@MAU_CHINH  màu nút, chip, điểm nhấn (xanh)
const Color kAccent = Color(
    0xFFFF7A29); // cam "đèn flash": giá, giảm giá, mua ngay  // @@MAU_PHU  màu giá, giảm giá, nút Mua ngay (cam)

// @@GRADIENT_NEN  nền gradient: đăng nhập, dashboard, dải tìm kiếm
const LinearGradient kBrandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [kNavy, kPrimary],
);

// @@GRADIENT_CAM  gradient cam: nhãn giảm giá, logo
const LinearGradient kAccentGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF9A44), kAccent],
);

// Nền gradient có hai vòng tròn mờ trang trí (gợi hình ống kính).
// Không truyền child thì dùng làm nền full màn hình (đặt trong Positioned.fill).
// @@NEN_TRANG_TRI  nền gradient + 2 vòng tròn mờ (đổi độ mờ ở _ring)
class BrandBackdrop extends StatelessWidget {
  final Widget? child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;

  const BrandBackdrop({
    super.key,
    this.child,
    this.borderRadius,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: kBrandGradient,
        borderRadius: borderRadius,
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -40,
            child: _ring(190, 0.07),
          ),
          Positioned(
            bottom: -70,
            left: -50,
            child: _ring(210, 0.05),
          ),
          if (child != null) Padding(padding: padding, child: child),
        ],
      ),
    );
  }

  Widget _ring(double size, double opacity) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(opacity),
        ),
      );
}

// Biểu tượng máy ảnh trong vòng tròn cam, dùng làm logo
// @@LOGO  vòng tròn cam + biểu tượng máy ảnh (đổi icon ở Icons.photo_camera)
class LogoBadge extends StatelessWidget {
  final double size;
  const LogoBadge({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: kAccentGradient,
        boxShadow: [
          BoxShadow(
            color: kAccent.withOpacity(0.45),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(Icons.photo_camera, color: Colors.white, size: size * 0.5),
    );
  }
}
