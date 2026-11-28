import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Appsettings.dart';
import 'Homescreen.dart';
import 'providers/auth_notifier.dart';

// ======================================================================
// ĐĂNG NHẬP (GD 1) - đăng nhập thật bằng DummyJSON (username, không phải email)
// Tài khoản thử: emilys / emilyspass
// ======================================================================
// @@MAN_DANG_NHAP  màn hình đăng nhập
class MyLoginScreen extends StatefulWidget {
  const MyLoginScreen({super.key});

  @override
  State<MyLoginScreen> createState() => _MyLoginScreenState();
}

class _MyLoginScreenState extends State<MyLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _hidePass = true; // ẩn/hiện mật khẩu
  bool _remember = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _dangNhap() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context
        .read<AuthNotifier>()
        .login(_userCtrl.text.trim(), _passCtrl.text);
    if (ok && mounted) {
      // Đăng nhập thành công -> sang màn hình chính (thay thế, không quay lại được)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MyHomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
              child:
                  BrandBackdrop()), // @@NEN_DANG_NHAP  nền gradient (đổi màu ở kBrandGradient trong ui_kit.dart)
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LogoBadge(
                          size:
                              84), // @@LOGO_DANG_NHAP  logo tròn cam (size = kích thước)
                      const SizedBox(height: 16),
                      const Text(
                        "Camera Shop", // @@TEN_APP  tên cửa hàng hiện ở màn đăng nhập (cỡ chữ: fontSize bên dưới)
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr(context,
                            "Máy ảnh chính hãng, giao nhanh toàn quốc"), // @@KHAU_HIEU  câu giới thiệu dưới tên app (nhớ sửa cả @@TU_DIEN_DICH)
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        elevation:
                            10, // @@THE_DANG_NHAP  thẻ trắng chứa form (đổ bóng; bo góc 24 ở dòng dưới)
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tr(context,
                                      "Chào mừng trở lại"), // @@CHU_CHAO_MUNG  tiêu đề trong thẻ đăng nhập
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 20),
                                TextFormField(
                                  controller: _userCtrl,
                                  decoration: InputDecoration(
                                    labelText: tr(context, "Tên đăng nhập"),
                                    hintText: "emilys",
                                    border: const OutlineInputBorder(),
                                    prefixIcon: const Icon(Icons.person),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return trNow(
                                          "Vui lòng nhập tên đăng nhập");
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _passCtrl,
                                  obscureText: _hidePass,
                                  decoration: InputDecoration(
                                    labelText: tr(context, "Mật khẩu"),
                                    border: const OutlineInputBorder(),
                                    prefixIcon: const Icon(Icons.lock),
                                    suffixIcon: IconButton(
                                      icon: Icon(_hidePass
                                          ? Icons.visibility_off
                                          : Icons.visibility),
                                      onPressed: () => setState(
                                          () => _hidePass = !_hidePass),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return trNow("Vui lòng nhập mật khẩu");
                                    }
                                    return null;
                                  },
                                ),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _remember,
                                      onChanged: (v) => setState(
                                          () => _remember = v ?? false),
                                    ),
                                    Expanded(
                                      child: Text(
                                          tr(context, "Ghi nhớ đăng nhập")),
                                    ),
                                  ],
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const MyForgotPasswordScreen(),
                                      ),
                                    ),
                                    child: Text(tr(context, "Quên mật khẩu?")),
                                  ),
                                ),
                                // Lỗi từ server (sai mật khẩu, mất mạng...) bằng tiếng Việt, màu đỏ
                                if (auth.error != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Text(
                                      tr(context, auth.error!),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ),
                                SizedBox(
                                  width: double.infinity,
                                  height: 46,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kPrimary,
                                      foregroundColor: Colors.white,
                                    ),
                                    // @@NUT_DANG_NHAP  nút Đăng nhập (màu: backgroundColor ngay phía trên)
                                    // onPressed: null -> nút mờ, không bấm hai lần được
                                    onPressed:
                                        auth.isLoading ? null : _dangNhap,
                                    child: auth.isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2.5),
                                          )
                                        : Text(tr(context, "Đăng nhập")),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(tr(context, "Chưa có tài khoản?")),
                                    TextButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const MyRegisterScreen(),
                                        ),
                                      ),
                                      child: Text(tr(context, "Đăng ký")),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// ĐĂNG KÝ
// ======================================================================
// @@MAN_DANG_KY  màn hình đăng ký
class MyRegisterScreen extends StatefulWidget {
  const MyRegisterScreen({super.key});

  @override
  State<MyRegisterScreen> createState() => _MyRegisterScreenState();
}

class _MyRegisterScreenState extends State<MyRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _agree = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _dangKy() {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trNow("Bạn cần đồng ý với điều khoản"))),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${trNow("Đăng ký thành công:")} ${_nameCtrl.text}"),
      ),
    );
    Navigator.pop(context); // quay lại màn hình đăng nhập
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, "Đăng ký"))),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr(context, "Tạo tài khoản mới"),
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(
                          labelText: tr(context, "Họ và tên"),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? trNow("Vui lòng nhập họ tên")
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: tr(context, "Email"),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.email),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return trNow("Vui lòng nhập email");
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return trNow("Email không hợp lệ");
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: tr(context, "Số điện thoại"),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.phone),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return trNow("Vui lòng nhập số điện thoại");
                          }
                          if (!RegExp(r'^0\d{9}$').hasMatch(v.trim())) {
                            return trNow(
                                "Số điện thoại gồm 10 số, bắt đầu bằng 0");
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _hidePass,
                        decoration: InputDecoration(
                          labelText: tr(context, "Mật khẩu"),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(_hidePass
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _hidePass = !_hidePass),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return trNow("Vui lòng nhập mật khẩu");
                          }
                          if (v.length < 6) {
                            return trNow("Mật khẩu tối thiểu 6 ký tự");
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmCtrl,
                        obscureText: _hideConfirm,
                        decoration: InputDecoration(
                          labelText: tr(context, "Nhập lại mật khẩu"),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_hideConfirm
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _hideConfirm = !_hideConfirm),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return trNow("Vui lòng nhập lại mật khẩu");
                          }
                          if (v != _passCtrl.text) {
                            return trNow("Mật khẩu nhập lại không khớp");
                          }
                          return null;
                        },
                      ),
                      Row(
                        children: [
                          Checkbox(
                            value: _agree,
                            onChanged: (v) =>
                                setState(() => _agree = v ?? false),
                          ),
                          Expanded(
                            child: Text(
                              tr(context, "Tôi đồng ý với điều khoản sử dụng"),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _dangKy,
                          child: Text(tr(context, "Đăng ký")),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(tr(context, "Đã có tài khoản? Đăng nhập")),
                      ),
                    ],
                  ),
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
// QUÊN MẬT KHẨU
// ======================================================================
// @@MAN_QUEN_MAT_KHAU  màn hình quên mật khẩu
class MyForgotPasswordScreen extends StatefulWidget {
  const MyForgotPasswordScreen({super.key});

  @override
  State<MyForgotPasswordScreen> createState() => _MyForgotPasswordScreenState();
}

class _MyForgotPasswordScreenState extends State<MyForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _daGui = false; // đã gửi yêu cầu hay chưa

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _guiYeuCau() {
    if (_formKey.currentState!.validate()) {
      setState(() => _daGui = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${trNow("Đã gửi link đặt lại mật khẩu tới")} ${_emailCtrl.text}",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, "Quên mật khẩu"))),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.orange,
                        child: Icon(Icons.lock_reset,
                            color: Colors.white, size: 36),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tr(context, "Quên mật khẩu?"),
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(context,
                            "Nhập email đã đăng ký, chúng tôi sẽ gửi link để bạn đặt lại mật khẩu."),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: tr(context, "Email"),
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.email),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return trNow("Vui lòng nhập email");
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return trNow("Email không hợp lệ");
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _guiYeuCau,
                          child: Text(
                            tr(context, _daGui ? "Gửi lại" : "Gửi yêu cầu"),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(tr(context, "Quay lại đăng nhập")),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
