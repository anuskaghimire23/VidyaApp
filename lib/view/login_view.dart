import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController controller = Get.find<AuthController>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final List<String> schools = ["LFES School", "GEMS School"];
  String selectedSchool = "GEMS School";

  static const Color primaryColor = Color(0xFF3A449B);
  static const Color backgroundColor = Color(0xFFF7F8FC);
  static const Color textColor = Color(0xFF1B1D28);

  // Reference screen size (dp). All numbers below are in this coordinate space.
  static const double designWidth = 390;
  static const double designHeight = 810;

  TextStyle font(double size, Color color,
          [FontWeight weight = FontWeight.w400]) =>
      GoogleFonts.poppins(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: 1.5,
      );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        // Purple strip at the bottom of the screen.
        bottomNavigationBar: Container(
          height: MediaQuery.paddingOf(context).bottom > 34
              ? MediaQuery.paddingOf(context).bottom
              : 34,
          color: const Color(0xFF525ABF),
        ),
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              // Scales the whole design to the screen width.
              child: FittedBox(
                fit: BoxFit.fitWidth,
                child: SizedBox(
                  width: designWidth,
                  height: designHeight,
                  child: MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.noScaling),
                    child: Form(key: formKey, child: _content()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: CustomPaint(painter: _BackgroundPainter())),

        // Logo
        Positioned(
          top: 131,
          left: (designWidth - 150) / 2,
          child: Image.asset(
            "assets/images/logo.png",
            width: 150,
            height: 150,
            fit: BoxFit.contain,
          ),
        ),

        // Heading
        Positioned(
          top: 308,
          left: 0,
          right: 0,
          child: Text(
            "Log In To Your Account",
            textAlign: TextAlign.center,
            style: font(22, textColor, FontWeight.w700),
          ),
        ),

        Positioned(
          top: 372,
          left: 28,
          child: Text(
            "Select School",
            style: font(13, textColor, FontWeight.w600),
          ),
        ),

        // School dropdown
        Positioned(
          top: 399.5,
          left: 28,
          right: 28,
          height: 55,
          child: _schoolSelector(),
        ),

        _fieldShadow(473.5),
        _fieldShadow(544),

        // Email
        Positioned(
          top: 473.5,
          left: 28,
          right: 28,
          child: TextFormField(
            controller: controller.email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            style: font(14, textColor),
            decoration: _decoration("E-mail or Username"),
            validator: (value) =>
                value == null || value.isEmpty ? "Email Required" : null,
          ),
        ),

        // Password
        Positioned(
          top: 544,
          left: 28,
          right: 28,
          child: Obx(
            () => TextFormField(
              controller: controller.password,
              obscureText: controller.obsecure.value,
              style: font(14, textColor),
              decoration: _decoration(
                "Password",
                suffix: Padding(
                  padding: const EdgeInsets.only(right: 3),
                  child: IconButton(
                    onPressed: controller.visibility,
                    icon: Icon(
                      controller.obsecure.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? "Password Required" : null,
            ),
          ),
        ),

        // Forgot password
        Positioned(
          top: 610.5,
          right: 28,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Get.toNamed(AppRoutes.forgotpass),
            child: Text(
              "Forget Password?",
              style: font(13, const Color(0xFF4A55C0), FontWeight.w500).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF4A55C0),
              ),
            ),
          ),
        ),

        // Login button
        Positioned(
          top: 672,
          left: 28,
          right: 28,
          height: 54,
          child: FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                controller.login();
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: primaryColor,
              elevation: 0,
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(27),
              ),
            ),
            child: Obx(
              () => controller.isLoading.value
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      "Login",
                      style: font(16, Colors.white, FontWeight.w600),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _schoolSelector() {
    return PopupMenuButton<String>(
      tooltip: "Select School",
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      color: Colors.white,
      constraints: const BoxConstraints(minWidth: 300),
      onSelected: (value) => setState(() => selectedSchool = value),
      itemBuilder: (context) => schools
          .map(
            (school) => PopupMenuItem<String>(
              value: school,
              child: Text(school, style: font(14, textColor)),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.only(left: 16, right: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F1F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE4E6EE)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedSchool,
                textAlign: TextAlign.center,
                style: font(14, const Color(0xFF7A7F92), FontWeight.w500),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 24,
              color: Color(0xFF8A90A2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldShadow(double top) {
    return Positioned(
      top: top,
      left: 28,
      right: 28,
      height: 56.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(29),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(29),
      borderSide: BorderSide.none,
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: font(14, const Color(0xFF9CA3B4)).copyWith(letterSpacing: 0.5),
      filled: true,
      fillColor: Colors.white,
      isCollapsed: true,
      // 14 * 1.5 line height + 2 * 17.75 = 56.5
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 22, vertical: 17.75),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(maxHeight: 56.5),
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      errorBorder: border,
      focusedErrorBorder: border,
      errorStyle: font(10, Colors.red),
    );
  }
}

/// Soft background shapes.
class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // The paths are traced on a 724 wide copy of the design.
    canvas.scale(size.width / 724);

    void draw(Path path, int color) =>
        canvas.drawPath(path, Paint()..color = Color(color));

    // Top right
    draw(
      Path()
        ..moveTo(445, 88)
        ..lineTo(724, 88)
        ..lineTo(724, 413)
        ..lineTo(660, 413)
        ..cubicTo(600, 330, 500, 210, 445, 88),
      0xFFE8EBF2,
    );
    // Leaf
    draw(
      Path()
        ..moveTo(522, 157)
        ..cubicTo(610, 120, 698, 200, 698, 330)
        ..cubicTo(698, 420, 668, 490, 637, 540)
        ..cubicTo(560, 505, 492, 390, 492, 270)
        ..cubicTo(492, 220, 500, 180, 522, 157),
      0xFFEEF1F6,
    );
    // Behind the fields
    draw(
      Path()
        ..moveTo(303, 760)
        ..cubicTo(350, 735, 480, 735, 535, 760)
        ..lineTo(535, 880)
        ..cubicTo(530, 970, 500, 1040, 440, 1050)
        ..cubicTo(380, 1040, 325, 960, 303, 850)
        ..close(),
      0xFFF0F1F6,
    );
    // Bottom band
    draw(
      Path()
        ..moveTo(724, 1095)
        ..cubicTo(640, 1170, 560, 1215, 450, 1248)
        ..cubicTo(320, 1290, 100, 1370, 0, 1500)
        ..lineTo(0, 1514)
        ..lineTo(724, 1514)
        ..close(),
      0xFFEEF1F6,
    );
    // Left
    draw(
      Path()
        ..moveTo(0, 635)
        ..cubicTo(50, 650, 66, 730, 62, 840)
        ..cubicTo(130, 940, 170, 1100, 172, 1350)
        ..cubicTo(110, 1385, 45, 1445, 0, 1500)
        ..close(),
      0xFFE8EBF2,
    );
    draw(
      Path()
        ..moveTo(0, 790)
        ..cubicTo(40, 800, 62, 840, 55, 900)
        ..cubicTo(45, 960, 20, 1000, 0, 1020)
        ..close(),
      0xFFE5E8F0,
    );
    // Bottom right
    draw(
      Path()
        ..moveTo(724, 1265)
        ..cubicTo(600, 1295, 470, 1370, 398, 1432)
        ..lineTo(398, 1514)
        ..lineTo(724, 1514)
        ..close(),
      0xFFE6EAF3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}