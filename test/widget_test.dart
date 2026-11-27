import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitwise_app/main.dart';
import 'package:splitwise_app/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SplitwiseApp renders home screen with clear You Get/You Pay cards', (WidgetTester tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(SplitwiseApp(appState: appState));
    await tester.pumpAndSettle();

    // Verify app title
    expect(find.text('Splitwise'), findsOneWidget);

    // Verify clear terminology cards
    expect(find.text('Money coming to you'), findsOneWidget);
    expect(find.text('You Pay'), findsOneWidget);
    expect(find.text('You Get'), findsOneWidget);

    // Verify seeded groups appear
    expect(find.text('Goa Weekend Trip 🏖️'), findsOneWidget);
    expect(find.text('Apartment 4B 🏠'), findsOneWidget);

    // Verify navigation tabs
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);

    // Verify Split a Bill action
    expect(find.text('Split a Bill'), findsOneWidget);
  });

  testWidgets('SplitwiseApp renders LoginScreen when logged out and logs in via Quick Demo', (WidgetTester tester) async {
    final appState = AppState();
    await appState.init();
    await appState.logout();

    await tester.pumpWidget(SplitwiseApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('Quick Demo as Alex'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);

    await tester.tap(find.text('Quick Demo as Alex'));
    await tester.pumpAndSettle();

    expect(find.text('Splitwise'), findsOneWidget);
    expect(find.text('Money coming to you'), findsOneWidget);
  });
}
