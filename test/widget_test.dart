import 'package:flutter_test/flutter_test.dart';
import 'package:commands/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DevCommandsApp());
    expect(find.text('DevCommands'), findsWidgets);
  });
}
