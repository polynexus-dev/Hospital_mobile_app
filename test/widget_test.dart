import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health192_patient/app.dart';
import 'package:health192_patient/core/di/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    dotenv.testLoad(fileInput: '''
API_BASE_URL=https://api.hospital192.com/api/v1
APP_ENV=test
ENCRYPTION_KEY=192HealthSystemSecretKey2026DPDP
''');
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const Health192App());
    expect(find.byType(Health192App), findsOneWidget);
  });
}
