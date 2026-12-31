import 'package:ev_app/core/utils/version.dart';
import 'package:ev_app/features/auth/login_screen.dart';
import 'package:ev_app/main.dart';
import 'package:ev_app/models/app_user.dart';
import 'package:ev_app/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compares release versions numerically', () {
    expect(compareReleaseVersions('1.10.0', '1.9.9'), greaterThan(0));
    expect(compareReleaseVersions('2.0.0+12', '2.0'), 0);
    expect(compareReleaseVersions('1.0.1', '1.1.0'), lessThan(0));
  });

  test('reads user profiles', () {
    final user = AppUser.fromMap({
      'uid': 'uid',
      'name': 'Test User',
      'email': 'test@example.com',
      'phone': '',
      'photoUrl': '',
    });
    expect(user.uid, 'uid');
    expect(user.email, 'test@example.com');
  });

  testWidgets('login offers phone verification', (tester) async {
    await tester.pumpWidget(const EvChargingApp(initialRoute: EvRoutes.login));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Get OTP'), findsOneWidget);
    expect(find.text('Mobile number'), findsNWidgets(2));
  });
}
