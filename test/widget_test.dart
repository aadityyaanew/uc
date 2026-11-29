import 'package:flutter_test/flutter_test.dart';
import 'package:uc/main.dart';

void main() {
  testWidgets('Urban Company WebApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const UrbanCompanyApp());
    await tester.pump();
    expect(find.text('What are you looking for?'), findsOneWidget);
    expect(find.text('UC Home'), findsOneWidget);
  });
}

