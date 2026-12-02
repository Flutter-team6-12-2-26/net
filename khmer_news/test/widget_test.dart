import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_news/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('KhmerNewsApp builds splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KhmerNewsApp());
    expect(find.text('ព័ត៌មានខ្មែរ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
