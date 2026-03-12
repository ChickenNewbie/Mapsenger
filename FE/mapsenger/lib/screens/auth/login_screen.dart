import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // Đạo diễn 1: Lo cho Logo và hiệu ứng mờ nền Trắng
  late AnimationController _splashAnimController;
  late Animation<double> _logoScaleAnim;
  late Animation<double> _whiteBgFadeAnim;

  // Đạo diễn 2: Lo cho Form đăng nhập (Phình to và Rõ dần)
  late AnimationController _formAnimController;
  late Animation<double> _formFadeAnim;
  late Animation<double> _formSizeAnim; // Thay Slide bằng Size để đẩy logo lên

  @override
  void initState() {
    super.initState();

    // ─────────────────────────────────────────────
    // 1. Setup cho Màn hình chờ (Splash Screen)
    // ─────────────────────────────────────────────
    _splashAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500), // Kéo dài 1.5s để nhìn cho đã
    );

    // Bật nảy Logo trong 0.5s đầu
    _logoScaleAnim = CurvedAnimation(
      parent: _splashAnimController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
    );

    // Mờ dần nền Trắng tinh đi để lộ bản đồ trong 0.5s cuối
    _whiteBgFadeAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _splashAnimController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );

    // ─────────────────────────────────────────────
    // 2. Setup cho Form đăng nhập
    // ─────────────────────────────────────────────
    _formAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _formFadeAnim = CurvedAnimation(
      parent: _formAnimController,
      curve: Curves.easeIn,
    );

    // Hiệu ứng phình to chiều cao để tự động đẩy Logo lên trên
    _formSizeAnim = CurvedAnimation(
      parent: _formAnimController,
      curve: Curves.easeOutBack,
    );

    // ─────────────────────────────────────────────
    // 3. Kích hoạt chuỗi hành động
    // ─────────────────────────────────────────────
    _splashAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Khi nền trắng đã mờ xong, gọi Form đăng nhập hiện ra
        _formAnimController.forward();
      }
    });

    _splashAnimController.forward(); // Bấm máy quay!
  }

  @override
  void dispose() {
    _splashAnimController.dispose();
    _formAnimController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          alignment: Alignment.center, // Ép TẤT CẢ các lớp (layer) phải nằm ngay chính giữa
          children: [
            // ─────────────────────────────────────────────
            // Lớp 1: Bản đồ nền và Lớp phủ đen
            // ─────────────────────────────────────────────
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.jpg', // Ní nhớ dùng ảnh background KHÔNG có logo nha
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.4)),
            ),

            // ─────────────────────────────────────────────
            // Lớp 2: Màn hình Trắng tinh
            // ─────────────────────────────────────────────
            FadeTransition(
              opacity: _whiteBgFadeAnim,
              child: Container(
                color: Colors.white,
                width: double.infinity,
                height: double.infinity,
              ),
            ),

            // ─────────────────────────────────────────────
            // Lớp 3: Nội dung chính (Logo + Form)
            // ─────────────────────────────────────────────
            Center(
              // CHÌA KHÓA FIX LỖI WEB: Khóa cứng chiều rộng tối đa là 420px. 
              // Điện thoại nhỏ hơn 420px thì nó tự co lại, Web to hơn thì nó nằm gọn ở giữa!
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center, // Ép logo và form vào giữa trục dọc
                    children: [
                      // LOGO
                      ScaleTransition(
                        scale: _logoScaleAnim,
                        child: Image.asset(
                          'assets/images/icon.png',
                          width: 180,
                          height: 180,
                        ),
                      ),

                      // FORM ĐĂNG NHẬP
                      SizeTransition(
                        sizeFactor: _formSizeAnim,
                        axisAlignment: 1.0,
                        child: FadeTransition(
                          opacity: _formFadeAnim,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 24.0),
                            child: Container(
                              width: double.infinity,
                              // Đã xóa cái BoxConstraint 400 ở đây vì bên ngoài đã có ConstrainedBox bọc rồi
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 30,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Sign In',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1A2B4A),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 32),

                                  InputField(
                                    controller: _emailController,
                                    hint: 'Email Address',
                                    icon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: 14),

                                  InputField(
                                    controller: _passwordController,
                                    hint: 'Password',
                                    icon: Icons.lock_outline,
                                    obscureText: _obscurePassword,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: const Color(0xFF90A4BD),
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() => _obscurePassword =
                                            !_obscurePassword);
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GestureDetector(
                                      onTap: () {},
                                      child: const Text(
                                        'Forgot Password?',
                                        style: TextStyle(
                                          color: Color(0xFF2196F3),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 28),

                                  SignInButton(
                                    onPressed: () {
                                      // TODO: Gắn API Node.js vào đây
                                    },
                                  ),
                                  const SizedBox(height: 24),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        "Don't have an account? ",
                                        style: TextStyle(
                                          color: Color(0xFF6B7C93),
                                          fontSize: 14,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {},
                                        child: const Text(
                                          'Sign Up',
                                          style: TextStyle(
                                            color: Color(0xFF4CAF50),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// ─────────────────────────────────────────────
// Custom Reusable Components 
// ─────────────────────────────────────────────

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const InputField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FB),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: const Color(0xFFDDE6F0), width: 1.2),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Color(0xFF1A2B4A),
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFFADB9C9),
            fontSize: 15,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.only(left: 6),
            child: Icon(icon, color: const Color(0xFF2D6EA5), size: 20),
          ),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        ),
      ),
    );
  }
}

class SignInButton extends StatefulWidget {
  final VoidCallback onPressed;
  const SignInButton({super.key, required this.onPressed});

  @override
  State<SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends State<SignInButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.96,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnim = _ctrl;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTapDown: (_) => _ctrl.reverse(),
        onTapUp: (_) {
          _ctrl.forward();
          widget.onPressed();
        },
        onTapCancel: () => _ctrl.forward(),
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6CC63A), Color(0xFF4CAF50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4CAF50).withOpacity(0.45),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Text(
            'Sign In',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}