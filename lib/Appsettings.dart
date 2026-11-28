import 'package:flutter/material.dart';
import 'ui_kit.dart';

export 'ui_kit.dart'; // màu + widget thương hiệu: import Appsettings là có luôn

// ===== Các ngôn ngữ hỗ trợ =====
enum AppLang { vi, en, th, zh, ja, ko }

// Tên hiển thị của từng ngôn ngữ (viết bằng chính ngôn ngữ đó)
// @@TEN_NGON_NGU  tên hiển thị từng ngôn ngữ
const Map<AppLang, String> kLangNames = {
  AppLang.vi: "Tiếng Việt",
  AppLang.en: "English",
  AppLang.th: "ไทย",
  AppLang.zh: "中文",
  AppLang.ja: "日本語",
  AppLang.ko: "한국어",
};

// ===== Cài đặt dùng chung cho cả ứng dụng (chế độ tối + ngôn ngữ) =====
class AppSettings extends ChangeNotifier {
  bool darkMode = false;
  AppLang lang = AppLang.vi;
  String fontSize = "Vừa"; // "Nhỏ" / "Vừa" / "Lớn"

  // Giữ lại để code cũ (nếu có) vẫn chạy
  bool get isEnglish => lang == AppLang.en;
  String get langName => kLangNames[lang]!;

  // Hệ số phóng to chữ ứng với cỡ chữ đang chọn
  double get fontScale {
    switch (fontSize) {
      case "Nhỏ":
        return 0.85; // @@CO_CHU_NHO  hệ số chữ "Nhỏ"
      case "Lớn":
        return 1.25; // @@CO_CHU_LON  hệ số chữ "Lớn"
      default:
        return 1.0; // @@CO_CHU_VUA  hệ số chữ "Vừa"
    }
  }

  void setFontSize(String v) {
    fontSize = v;
    notifyListeners();
  }

  void setDark(bool v) {
    darkMode = v;
    notifyListeners(); // báo cho toàn app vẽ lại
  }

  void setLang(AppLang v) {
    lang = v;
    notifyListeners();
  }

  // Chọn ngôn ngữ theo tên hiển thị (dùng cho hộp chọn trong Cài đặt)
  void setLangByName(String name) {
    for (final e in kLangNames.entries) {
      if (e.value == name) {
        setLang(e.key);
        return;
      }
    }
  }

  void setEnglish(bool v) => setLang(v ? AppLang.en : AppLang.vi);
}

// Một đối tượng duy nhất dùng ở mọi màn hình
final appSettings = AppSettings();

// Bọc mỗi màn hình: tự áp giao diện sáng/tối và vẽ lại khi đổi chế độ / ngôn ngữ.
// Nhờ vậy KHÔNG cần sửa main.dart.
class AppShell extends StatelessWidget {
  final WidgetBuilder builder;
  const AppShell({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        return Theme(
          data: appSettings.darkMode ? darkTheme : lightTheme,
          // đổi cỡ chữ: phóng to / thu nhỏ toàn bộ chữ trong màn hình
          child: Builder(
            builder: (ctx) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(
                textScaler: TextScaler.linear(appSettings.fontScale),
              ),
              child: Builder(builder: builder),
            ),
          ),
        );
      },
    );
  }
}

// ===== Giao diện sáng / tối =====
// Phần dùng chung cho cả hai chế độ: bo góc mềm hơn, nút/ô nhập/thanh điều hướng
// đồng bộ một kiểu. Màu từng chế độ truyền vào qua tham số.
// @@THEME_CHUNG  kiểu giao diện dùng chung cho sáng + tối
ThemeData _buildTheme({
  required Brightness brightness,
  required Color scaffold,
  required Color card,
  required Color appBar,
  required Color navBar,
  required Color inputFill,
  ColorScheme? scheme,
}) {
  final dark = brightness == Brightness.dark;
  final cs = scheme ??
      ColorScheme.fromSeed(seedColor: kPrimary, brightness: brightness)
          .copyWith(primary: dark ? null : kPrimary, secondary: kAccent);
  final radius = BorderRadius.circular(14);

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: c, width: w),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: cs,
    scaffoldBackgroundColor:
        scaffold, // @@NEN_APP  màu nền màn hình (giá trị ở lightTheme / darkTheme bên dưới)
    appBarTheme: AppBarTheme(
      // @@APPBAR_THEME  thanh tiêu đề phía trên
      backgroundColor: appBar,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: const TextStyle(
        // @@CHU_TIEU_DE_APPBAR  cỡ chữ / độ đậm tiêu đề
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: Colors.white,
      ),
    ),
    cardTheme: CardTheme(
      // @@THE_CARD  kiểu thẻ mặc định
      color: card,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withOpacity(dark ? 0.6 : 0.18),
    ),
    filledButtonTheme: FilledButtonThemeData(
      // @@NUT_FILLED  kiểu nút FilledButton (bo góc, chữ)
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      // @@O_NHAP_LIEU  kiểu mọi ô nhập liệu (viền, nền, bo góc)
      filled: true,
      fillColor: inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(cs.outlineVariant),
      enabledBorder: border(cs.outlineVariant),
      focusedBorder: border(cs.primary, 2),
      errorBorder: border(cs.error),
      focusedErrorBorder: border(cs.error, 2),
    ),
    chipTheme: ChipThemeData(
      // @@CHIP  kiểu chip danh mục
      shape: const StadiumBorder(),
      side: BorderSide(color: cs.outlineVariant),
    ),
    navigationBarTheme: NavigationBarThemeData(
      // @@THANH_TAB_DUOI  thanh điều hướng phía dưới
      backgroundColor: navBar,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black,
      height: 68,
      indicatorColor:
          dark ? const Color(0xFF1F3A66) : kPrimary.withOpacity(0.14),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      // @@THONG_BAO_SNACKBAR  thông báo nổi
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    dividerTheme: const DividerThemeData(space: 1, thickness: 0.8),
  );
}

// @@THEME_SANG  chế độ sáng: sửa màu ở 5 dòng bên dưới
final ThemeData lightTheme = _buildTheme(
  brightness: Brightness.light,
  scaffold: const Color(
      0xFFF3F5FA), // nền xám xanh nhạt để thẻ trắng nổi lên  // @@NEN_SANG  màu nền màn hình chế độ sáng
  card: Colors.white, // @@MAU_THE_SANG  màu thẻ chế độ sáng
  appBar:
      kNavy, // @@MAU_APPBAR_SANG  thanh tiêu đề chế độ sáng (sửa kNavy ở ui_kit.dart)
  navBar: Colors.white, // @@MAU_NAVBAR_SANG  thanh tab dưới chế độ sáng
  inputFill: Colors.white, // @@MAU_O_NHAP_SANG  nền ô nhập liệu chế độ sáng
);

// Nền đen, chữ trắng
// @@THEME_TOI  chế độ tối: sửa màu ở 5 dòng bên dưới
final ThemeData darkTheme = _buildTheme(
  brightness: Brightness.dark,
  scaffold: Colors.black, // @@NEN_TOI  màu nền màn hình chế độ tối
  card: const Color(0xFF1A1A1A), // @@MAU_THE_TOI  màu thẻ chế độ tối
  appBar: Colors.black, // @@MAU_APPBAR_TOI  thanh tiêu đề chế độ tối
  navBar:
      const Color(0xFF111111), // @@MAU_NAVBAR_TOI  thanh tab dưới chế độ tối
  inputFill:
      const Color(0xFF1A1A1A), // @@MAU_O_NHAP_TOI  nền ô nhập liệu chế độ tối
  scheme: ColorScheme.fromSeed(
    seedColor: kPrimary,
    brightness: Brightness.dark,
    surface: Colors.black,
    onSurface: Colors.white,
  ),
);

// ===== Dịch tiếng Việt -> Anh / Thái / Trung / Nhật / Hàn =====  // @@HAM_DICH  hàm tr() / trNow(): chọn chữ theo ngôn ngữ
// Dùng trong build(): Text(tr(context, "Đăng nhập"))
String tr(BuildContext context, String vi) => trNow(vi);

// Dùng trong hàm xử lý sự kiện (validator, SnackBar...): không cần context
String trNow(String vi) {
  final lang = appSettings.lang;
  if (lang == AppLang.vi) return vi;
  final row = _tr[vi];
  if (row == null) return vi; // chưa có bản dịch -> giữ tiếng Việt
  final i = lang.index - 1; // en=0, th=1, zh=2, ja=3, ko=4
  return i < row.length ? row[i] : vi;
}

// Mỗi dòng: "tiếng Việt": [English, ไทย, 中文, 日本語, 한국어]
// Thêm chữ mới: thêm 1 dòng theo đúng thứ tự 5 ngôn ngữ trên.
// @@TU_DIEN_DICH  mỗi dòng: "tiếng Việt": [Anh, Thái, Trung, Nhật, Hàn]
const Map<String, List<String>> _tr = {
  "Đăng nhập": ["Login", "เข้าสู่ระบบ", "登录", "ログイン", "로그인"],
  "Chào mừng trở lại": [
    "Welcome back",
    "ยินดีต้อนรับกลับมา",
    "欢迎回来",
    "おかえりなさい",
    "다시 오신 것을 환영합니다"
  ],
  "Email": ["Email", "อีเมล", "电子邮箱", "メールアドレス", "이메일"],
  "Vui lòng nhập email": [
    "Please enter your email",
    "กรุณากรอกอีเมล",
    "请输入邮箱",
    "メールアドレスを入力してください",
    "이메일을 입력해 주세요"
  ],
  "Email không hợp lệ": [
    "Invalid email",
    "อีเมลไม่ถูกต้อง",
    "邮箱格式无效",
    "メールアドレスが正しくありません",
    "올바르지 않은 이메일입니다"
  ],
  "Mật khẩu": ["Password", "รหัสผ่าน", "密码", "パスワード", "비밀번호"],
  "Vui lòng nhập mật khẩu": [
    "Please enter your password",
    "กรุณากรอกรหัสผ่าน",
    "请输入密码",
    "パスワードを入力してください",
    "비밀번호를 입력해 주세요"
  ],
  "Mật khẩu tối thiểu 6 ký tự": [
    "Password must be at least 6 characters",
    "รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร",
    "密码至少需要6个字符",
    "パスワードは6文字以上にしてください",
    "비밀번호는 6자 이상이어야 합니다"
  ],
  "Ghi nhớ đăng nhập": [
    "Remember me",
    "จดจำการเข้าสู่ระบบ",
    "记住登录",
    "ログイン状態を保存",
    "로그인 상태 유지"
  ],
  "Quên mật khẩu?": [
    "Forgot password?",
    "ลืมรหัสผ่าน?",
    "忘记密码？",
    "パスワードをお忘れですか？",
    "비밀번호를 잊으셨나요?"
  ],
  "Chưa có tài khoản?": [
    "Don't have an account?",
    "ยังไม่มีบัญชี?",
    "还没有账号？",
    "アカウントをお持ちでないですか？",
    "계정이 없으신가요?"
  ],
  "Đăng ký": ["Register", "ลงทะเบียน", "注册", "新規登録", "회원가입"],
  "Tạo tài khoản mới": [
    "Create a new account",
    "สร้างบัญชีใหม่",
    "创建新账号",
    "新しいアカウントを作成",
    "새 계정 만들기"
  ],
  "Họ và tên": ["Full name", "ชื่อ-นามสกุล", "姓名", "氏名", "이름"],
  "Vui lòng nhập họ tên": [
    "Please enter your full name",
    "กรุณากรอกชื่อ-นามสกุล",
    "请输入姓名",
    "氏名を入力してください",
    "이름을 입력해 주세요"
  ],
  "Số điện thoại": ["Phone number", "หมายเลขโทรศัพท์", "手机号码", "電話番号", "전화번호"],
  "Vui lòng nhập số điện thoại": [
    "Please enter your phone number",
    "กรุณากรอกหมายเลขโทรศัพท์",
    "请输入手机号码",
    "電話番号を入力してください",
    "전화번호를 입력해 주세요"
  ],
  "Số điện thoại gồm 10 số, bắt đầu bằng 0": [
    "Phone number must have 10 digits and start with 0",
    "หมายเลขโทรศัพท์ต้องมี 10 หลักและขึ้นต้นด้วย 0",
    "手机号码须为10位数字，以0开头",
    "電話番号は0から始まる10桁の数字にしてください",
    "전화번호는 0으로 시작하는 10자리 숫자여야 합니다"
  ],
  "Nhập lại mật khẩu": [
    "Confirm password",
    "ยืนยันรหัสผ่าน",
    "确认密码",
    "パスワード（確認）",
    "비밀번호 확인"
  ],
  "Vui lòng nhập lại mật khẩu": [
    "Please confirm your password",
    "กรุณายืนยันรหัสผ่าน",
    "请再次输入密码",
    "パスワードをもう一度入力してください",
    "비밀번호를 다시 입력해 주세요"
  ],
  "Mật khẩu nhập lại không khớp": [
    "Passwords do not match",
    "รหัสผ่านไม่ตรงกัน",
    "两次输入的密码不一致",
    "パスワードが一致しません",
    "비밀번호가 일치하지 않습니다"
  ],
  "Tôi đồng ý với điều khoản sử dụng": [
    "I agree to the terms of use",
    "ฉันยอมรับข้อกำหนดการใช้งาน",
    "我同意使用条款",
    "利用規約に同意します",
    "이용약관에 동의합니다"
  ],
  "Bạn cần đồng ý với điều khoản": [
    "You must agree to the terms",
    "คุณต้องยอมรับข้อกำหนด",
    "您需要同意条款",
    "規約に同意する必要があります",
    "약관에 동의해야 합니다"
  ],
  "Đăng ký thành công:": [
    "Registration successful:",
    "ลงทะเบียนสำเร็จ:",
    "注册成功：",
    "登録が完了しました：",
    "가입이 완료되었습니다:"
  ],
  "Đã có tài khoản? Đăng nhập": [
    "Already have an account? Login",
    "มีบัญชีอยู่แล้ว? เข้าสู่ระบบ",
    "已有账号？去登录",
    "アカウントをお持ちですか？ログイン",
    "이미 계정이 있으신가요? 로그인"
  ],
  "Quên mật khẩu": [
    "Forgot password",
    "ลืมรหัสผ่าน",
    "忘记密码",
    "パスワードを忘れた場合",
    "비밀번호 찾기"
  ],
  "Nhập email đã đăng ký, chúng tôi sẽ gửi link để bạn đặt lại mật khẩu.": [
    "Enter your registered email and we will send you a link to reset your password.",
    "กรอกอีเมลที่ลงทะเบียนไว้ แล้วเราจะส่งลิงก์สำหรับรีเซ็ตรหัสผ่านให้คุณ",
    "请输入注册时使用的邮箱，我们将向您发送重置密码的链接。",
    "登録済みのメールアドレスを入力してください。パスワード再設定用のリンクをお送りします。",
    "가입한 이메일을 입력하시면 비밀번호 재설정 링크를 보내드립니다."
  ],
  "Gửi yêu cầu": ["Send request", "ส่งคำขอ", "发送请求", "リクエストを送信", "요청 보내기"],
  "Gửi lại": ["Resend", "ส่งอีกครั้ง", "重新发送", "再送信", "다시 보내기"],
  "Quay lại đăng nhập": [
    "Back to login",
    "กลับไปหน้าเข้าสู่ระบบ",
    "返回登录",
    "ログインに戻る",
    "로그인으로 돌아가기"
  ],
  "Đã gửi link đặt lại mật khẩu tới": [
    "Password reset link sent to",
    "ส่งลิงก์รีเซ็ตรหัสผ่านไปที่",
    "重置密码链接已发送至",
    "パスワード再設定リンクを送信しました：",
    "비밀번호 재설정 링크를 보냈습니다:"
  ],
  "Cài đặt": ["Settings", "การตั้งค่า", "设置", "設定", "설정"],
  "Tài khoản": ["Account", "บัญชี", "账号", "アカウント", "계정"],
  "Nhận thông báo": [
    "Notifications",
    "รับการแจ้งเตือน",
    "接收通知",
    "通知を受け取る",
    "알림 받기"
  ],
  "Chế độ tối": ["Dark mode", "โหมดมืด", "深色模式", "ダークモード", "다크 모드"],
  "Nhớ đăng nhập": [
    "Remember login",
    "จดจำการเข้าสู่ระบบ",
    "记住登录",
    "ログイン状態を保存",
    "로그인 상태 유지"
  ],
  "Ứng dụng": ["App", "แอป", "应用", "アプリ", "앱"],
  "Hồ sơ cá nhân": ["My profile", "โปรไฟล์ของฉัน", "个人资料", "マイプロフィール", "내 프로필"],
  "Ngôn ngữ": ["Language", "ภาษา", "语言", "言語", "언어"],
  "Cỡ chữ": ["Font size", "ขนาดตัวอักษร", "字体大小", "文字サイズ", "글꼴 크기"],
  "Về ứng dụng": ["About", "เกี่ยวกับแอป", "关于应用", "アプリについて", "앱 정보"],
  "Chọn ngôn ngữ": ["Choose language", "เลือกภาษา", "选择语言", "言語を選択", "언어 선택"],
  "Chọn cỡ chữ": [
    "Choose font size",
    "เลือกขนาดตัวอักษร",
    "选择字体大小",
    "文字サイズを選択",
    "글꼴 크기 선택"
  ],
  "Nhỏ": ["Small", "เล็ก", "小", "小", "작게"],
  "Vừa": ["Medium", "กลาง", "中", "中", "보통"],
  "Lớn": ["Large", "ใหญ่", "大", "大", "크게"],
  "Phiên bản 1.0.0": [
    "Version 1.0.0",
    "เวอร์ชัน 1.0.0",
    "版本 1.0.0",
    "バージョン 1.0.0",
    "버전 1.0.0"
  ],
  "Nhóm 3 - Flutter": [
    "Group 3 - Flutter",
    "กลุ่ม 3 - Flutter",
    "第3组 - Flutter",
    "グループ3 - Flutter",
    "3조 - Flutter"
  ],
  "Đăng xuất": ["Log out", "ออกจากระบบ", "退出登录", "ログアウト", "로그아웃"],
  "Bạn có chắc chắn muốn đăng xuất không?": [
    "Are you sure you want to log out?",
    "คุณแน่ใจหรือไม่ว่าต้องการออกจากระบบ?",
    "确定要退出登录吗？",
    "本当にログアウトしますか？",
    "정말 로그아웃하시겠습니까?"
  ],
  "Hủy": ["Cancel", "ยกเลิก", "取消", "キャンセル", "취소"],
  "Đã bật thông báo": [
    "Notifications turned on",
    "เปิดการแจ้งเตือนแล้ว",
    "通知已开启",
    "通知をオンにしました",
    "알림이 켜졌습니다"
  ],
  "Đã tắt thông báo": [
    "Notifications turned off",
    "ปิดการแจ้งเตือนแล้ว",
    "通知已关闭",
    "通知をオフにしました",
    "알림이 꺼졌습니다"
  ],
  "Bạn có thông báo mới: Chào mừng bạn đến với ứng dụng!": [
    "New notification: Welcome to the app!",
    "การแจ้งเตือนใหม่: ยินดีต้อนรับสู่แอป!",
    "新通知：欢迎使用本应用！",
    "新しい通知：アプリへようこそ！",
    "새 알림: 앱에 오신 것을 환영합니다!"
  ],
  "Sản phẩm": ["Products", "สินค้า", "商品", "商品", "상품"],
  "Hồ sơ": ["Profile", "โปรไฟล์", "资料", "プロフィール", "프로필"],
  "Tất cả": ["All", "ทั้งหมด", "全部", "すべて", "전체"],
  "Máy ảnh": ["Cameras", "กล้อง", "相机", "カメラ", "카메라"],
  "Phụ kiện": ["Accessories", "อุปกรณ์เสริม", "配件", "アクセサリー", "액세서리"],
  "Lens": ["Lenses", "เลนส์", "镜头", "レンズ", "렌즈"],
  "Tìm máy ảnh, lens, phụ kiện...": [
    "Search cameras, lenses, accessories...",
    "ค้นหากล้อง เลนส์ อุปกรณ์เสริม...",
    "搜索相机、镜头、配件...",
    "カメラ、レンズ、アクセサリーを検索...",
    "카메라, 렌즈, 액세서리 검색..."
  ],
  "Không tìm thấy sản phẩm": [
    "No products found",
    "ไม่พบสินค้า",
    "未找到商品",
    "商品が見つかりません",
    "상품을 찾을 수 없습니다"
  ],
  "Thêm vào giỏ": [
    "Add to cart",
    "เพิ่มลงตะกร้า",
    "加入购物车",
    "カートに追加",
    "장바구니 담기"
  ],
  "Thêm vào giỏ hàng": [
    "Add to cart",
    "เพิ่มลงตะกร้า",
    "加入购物车",
    "カートに追加",
    "장바구니 담기"
  ],
  "Đã thêm vào giỏ hàng": [
    "Added to cart",
    "เพิ่มลงตะกร้าแล้ว",
    "已加入购物车",
    "カートに追加しました",
    "장바구니에 담았습니다"
  ],
  "Giỏ hàng": ["Cart", "ตะกร้าสินค้า", "购物车", "カート", "장바구니"],
  "Giỏ hàng trống": [
    "Your cart is empty",
    "ตะกร้าของคุณว่างเปล่า",
    "购物车是空的",
    "カートは空です",
    "장바구니가 비어 있습니다"
  ],
  "Tổng cộng": ["Total", "รวมทั้งหมด", "合计", "合計", "합계"],
  "Hãy thêm sản phẩm ở mục Sản phẩm": [
    "Add products from the Products tab",
    "เพิ่มสินค้าจากแท็บสินค้า",
    "请从“商品”页添加商品",
    "「商品」タブから商品を追加してください",
    "상품 탭에서 상품을 추가해 주세요"
  ],
  "Xóa giỏ hàng": ["Clear cart", "ล้างตะกร้า", "清空购物车", "カートを空にする", "장바구니 비우기"],
  "Tạm tính": ["Subtotal", "ยอดรวมย่อย", "小计", "小計", "소계"],
  "Phí vận chuyển": ["Shipping", "ค่าจัดส่ง", "运费", "送料", "배송비"],
  "Miễn phí": ["Free", "ฟรี", "免费", "無料", "무료"],
  "Thanh toán": ["Checkout", "ชำระเงิน", "结算", "お支払い", "결제"],
  "Xác nhận thanh toán": [
    "Confirm checkout",
    "ยืนยันการชำระเงิน",
    "确认结算",
    "お支払いの確認",
    "결제 확인"
  ],
  "Xác nhận": ["Confirm", "ยืนยัน", "确认", "確認", "확인"],
  "Đặt hàng thành công": [
    "Order placed successfully",
    "สั่งซื้อสำเร็จ",
    "下单成功",
    "ご注文が完了しました",
    "주문이 완료되었습니다"
  ],
  "Tiếp tục mua sắm": [
    "Continue shopping",
    "เลือกซื้อสินค้าต่อ",
    "继续购物",
    "買い物を続ける",
    "쇼핑 계속하기"
  ],
  "Đã xóa": ["Removed", "ลบแล้ว", "已删除", "削除しました", "삭제됨"],
  "Hoàn tác": ["Undo", "เลิกทำ", "撤销", "元に戻す", "실행 취소"],
  "Mua thêm": ["Spend", "ซื้อเพิ่มอีก", "再购买", "あと", "추가로"],
  "để được miễn phí vận chuyển": [
    "more for free shipping",
    "เพื่อรับจัดส่งฟรี",
    "即可免运费",
    "のご購入で送料無料",
    "더 구매하시면 무료배송"
  ],
  "Mô tả": ["Description", "รายละเอียด", "描述", "説明", "설명"],
  "Xem thêm": ["See more", "ดูเพิ่มเติม", "查看更多", "もっと見る", "더보기"],
  "Thu gọn": ["Show less", "ย่อลง", "收起", "閉じる", "접기"],
  "Mua ngay": ["Buy now", "ซื้อเลย", "立即购买", "今すぐ購入", "바로 구매"],
  "đánh giá": ["reviews", "รีวิว", "评价", "レビュー", "리뷰"],
  "Yêu thích": ["Favorites", "รายการโปรด", "收藏", "お気に入り", "즐겨찾기"],
  "Xóa tất cả": ["Clear all", "ล้างทั้งหมด", "全部清除", "すべて削除", "모두 삭제"],
  "Bỏ yêu thích": [
    "Remove from favorites",
    "นำออกจากรายการโปรด",
    "取消收藏",
    "お気に入りから削除",
    "즐겨찾기 해제"
  ],
  "Chưa có sản phẩm yêu thích": [
    "No favorite products yet",
    "ยังไม่มีสินค้าที่ชอบ",
    "暂无收藏商品",
    "お気に入りの商品はまだありません",
    "즐겨찾는 상품이 없습니다"
  ],
  "Chạm vào biểu tượng trái tim để lưu sản phẩm": [
    "Tap the heart icon to save a product",
    "แตะไอคอนหัวใจเพื่อบันทึกสินค้า",
    "点击爱心图标即可收藏商品",
    "ハートのアイコンをタップして商品を保存",
    "하트 아이콘을 눌러 상품을 저장하세요"
  ],
  "Đã thêm vào yêu thích": [
    "Added to favorites",
    "เพิ่มในรายการโปรดแล้ว",
    "已加入收藏",
    "お気に入りに追加しました",
    "즐겨찾기에 추가했습니다"
  ],
  "Đã bỏ khỏi yêu thích": [
    "Removed from favorites",
    "นำออกจากรายการโปรดแล้ว",
    "已取消收藏",
    "お気に入りから削除しました",
    "즐겨찾기에서 삭제했습니다"
  ],
  "Còn hàng": ["In stock", "มีสินค้า", "有货", "在庫あり", "재고 있음"],
  "Chính hãng": ["Genuine", "ของแท้", "正品", "正規品", "정품"],
  "Giao toàn quốc": [
    "Nationwide delivery",
    "จัดส่งทั่วประเทศ",
    "全国配送",
    "全国配送",
    "전국 배송"
  ],
  "Đổi trả 7 ngày": [
    "7-day returns",
    "คืนสินค้าได้ใน 7 วัน",
    "7天退换",
    "7日間返品可",
    "7일 이내 반품"
  ],
  "Tiết kiệm": ["You save", "คุณประหยัด", "为您节省", "お得額", "절약"],
  "Bài viết": ["Posts", "โพสต์", "帖子", "投稿", "게시물"],
  "Người theo dõi": ["Followers", "ผู้ติดตาม", "粉丝", "フォロワー", "팔로워"],
  "Đang theo dõi": ["Following", "กำลังติดตาม", "关注中", "フォロー中", "팔로잉"],
  "Theo dõi": ["Follow", "ติดตาม", "关注", "フォローする", "팔로우"],
  "Nhắn tin": ["Message", "ส่งข้อความ", "发消息", "メッセージ", "메시지"],
  "Sinh viên Công nghệ thông tin": [
    "Information Technology student",
    "นักศึกษาด้านเทคโนโลยีสารสนเทศ",
    "信息技术专业学生",
    "情報技術を学ぶ学生",
    "정보기술 전공 학생"
  ],
  "Máy ảnh chính hãng, giao nhanh toàn quốc": [
    "Genuine cameras, fast nationwide delivery",
    "กล้องของแท้ จัดส่งเร็วทั่วประเทศ",
    "正品相机，全国快速配送",
    "正規品のカメラ、全国へ迅速配送",
    "정품 카메라, 전국 빠른 배송"
  ],
  "Xin chào": ["Hello", "สวัสดี", "你好", "こんにちは", "안녕하세요"],
  "Tình hình cửa hàng hôm nay": [
    "Your store today",
    "ภาพรวมร้านค้าวันนี้",
    "今日店铺概况",
    "今日のショップの状況",
    "오늘의 매장 현황"
  ],
  "Tổng quan": ["Overview", "ภาพรวม", "概览", "概要", "개요"],
  "Đơn hàng": ["Orders", "คำสั่งซื้อ", "订单", "注文", "주문"],
  "Doanh thu": ["Revenue", "รายได้", "营收", "売上", "매출"],
  "Khách hàng": ["Customers", "ลูกค้า", "客户", "顧客", "고객"],
  "Đơn hàng gần đây": [
    "Recent orders",
    "คำสั่งซื้อล่าสุด",
    "最近订单",
    "最近の注文",
    "최근 주문"
  ],
  "Xem tất cả": ["See all", "ดูทั้งหมด", "查看全部", "すべて見る", "전체 보기"],
  "Chờ xác nhận": ["Pending", "รอยืนยัน", "待确认", "確認待ち", "확인 대기"],
  "Đang giao": ["Shipping", "กำลังจัดส่ง", "配送中", "配送中", "배송 중"],
  "Đã giao": ["Delivered", "จัดส่งแล้ว", "已送达", "配達済み", "배송 완료"],
  "Đã hủy": ["Cancelled", "ยกเลิกแล้ว", "已取消", "キャンセル済み", "취소됨"],
  "tr": ["M", "M", "M", "M", "M"],
  "tỷ": ["B", "B", "B", "B", "B"],
  "Thử lại": ["Retry", "ลองอีกครั้ง", "重试", "再試行", "다시 시도"],
  "Không kết nối được máy chủ. Kiểm tra mạng và thử lại.": [
    "Cannot connect to the server. Check your network and try again.",
    "ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ กรุณาตรวจสอบอินเทอร์เน็ตแล้วลองอีกครั้ง",
    "无法连接服务器，请检查网络后重试。",
    "サーバーに接続できません。ネットワークを確認して再試行してください。",
    "서버에 연결할 수 없습니다. 네트워크를 확인하고 다시 시도해 주세요."
  ],
  "Tên đăng nhập hoặc mật khẩu không đúng.": [
    "Incorrect username or password.",
    "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง",
    "用户名或密码不正确。",
    "ユーザー名またはパスワードが正しくありません。",
    "사용자 이름 또는 비밀번호가 올바르지 않습니다."
  ],
  "Phiên đăng nhập đã hết hạn.": [
    "Your session has expired.",
    "เซสชันหมดอายุแล้ว",
    "登录已过期。",
    "セッションの有効期限が切れました。",
    "세션이 만료되었습니다."
  ],
  "Không tìm thấy dữ liệu.": [
    "Data not found.",
    "ไม่พบข้อมูล",
    "未找到数据。",
    "データが見つかりません。",
    "데이터를 찾을 수 없습니다."
  ],
  "Đã có lỗi xảy ra. Vui lòng thử lại.": [
    "Something went wrong. Please try again.",
    "เกิดข้อผิดพลาด กรุณาลองอีกครั้ง",
    "出错了，请重试。",
    "エラーが発生しました。もう一度お試しください。",
    "오류가 발생했습니다. 다시 시도해 주세요."
  ],
  "Tên đăng nhập": ["Username", "ชื่อผู้ใช้", "用户名", "ユーザー名", "사용자 이름"],
  "Vui lòng nhập tên đăng nhập": [
    "Please enter your username",
    "กรุณากรอกชื่อผู้ใช้",
    "请输入用户名",
    "ユーザー名を入力してください",
    "사용자 이름을 입력해 주세요"
  ],
  "Bạn chưa đăng nhập": [
    "You are not logged in",
    "คุณยังไม่ได้เข้าสู่ระบบ",
    "您尚未登录",
    "ログインしていません",
    "로그인하지 않았습니다"
  ],
};
