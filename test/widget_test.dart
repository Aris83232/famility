import 'package:flutter_test/flutter_test.dart';

import 'package:famility/app/app.dart';

void main() {
  testWidgets('Famility app starts successfully', (tester) async {
    await tester.pumpWidget(const FamilityApp());

    expect(find.text('Famility'), findsOneWidget);
    expect(
      find.text('Your family tree will appear here.'),
      findsOneWidget,
    );
  });
}