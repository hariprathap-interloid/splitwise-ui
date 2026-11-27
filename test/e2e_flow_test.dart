import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitwise_app/main.dart';
import 'package:splitwise_app/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('E2E: Tap group, view Who Pays Who visual flow, record pay', (WidgetTester tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(SplitwiseApp(appState: appState));
    await tester.pumpAndSettle();

    // 1. Tap on Goa Weekend Trip group card
    final groupCard = find.text('Goa Weekend Trip 🏖️');
    expect(groupCard, findsOneWidget);
    await tester.tap(groupCard);
    await tester.pumpAndSettle();

    // Verify inside group detail
    expect(find.text('Beach Resort Villa Booking'), findsOneWidget);
    expect(find.text('Who Pays Who'), findsOneWidget);

    // 2. Switch to Who Pays Who tab
    await tester.tap(find.text('Who Pays Who'));
    await tester.pumpAndSettle();

    expect(find.text('Who Pays Who (Simplified)'), findsOneWidget);
    expect(find.text('Zero Math Needed'), findsOneWidget);
    expect(find.text('Pay'), findsWidgets);

    // 3. Tap the first Pay button
    await tester.tap(find.text('Pay').first);
    await tester.pumpAndSettle();

    // Verify Record Payment dialog appears
    expect(find.text('Record Payment'), findsOneWidget);
    expect(find.text('Confirm Payment'), findsOneWidget);

    // Confirm settlement
    await tester.tap(find.text('Confirm Payment'));
    await tester.pumpAndSettle();

    // Dialog closed
    expect(find.text('Confirm Payment'), findsNothing);
  });

  testWidgets('E2E: Switch tabs to Friends and Activity', (WidgetTester tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(SplitwiseApp(appState: appState));
    await tester.pumpAndSettle();

    // Tap Friends tab
    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();

    expect(find.text('Alice Smith'), findsOneWidget);
    expect(find.text('Bob Johnson'), findsOneWidget);

    // Tap Activity tab
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Highway Tolls & Rental Fuel'), findsOneWidget);
  });
}
