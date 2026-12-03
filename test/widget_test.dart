import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/controller/dashboard_controller.dart';
import 'package:vidya_app/main.dart';
import 'package:vidya_app/routes/app_routes.dart';

void main() {
  testWidgets('Login screen has its AuthController registered', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(Get.isRegistered<AuthController>(), isTrue);
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await Get.toNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    expect(Get.isRegistered<DashboardController>(), isTrue);
    expect(find.text('Categories'), findsOneWidget);
  });
}
