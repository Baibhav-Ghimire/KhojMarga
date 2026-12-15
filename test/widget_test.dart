import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khojmarga/main.dart';

void main() {
  testWidgets('MargaKhojApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MargaKhojApp()));
    expect(find.byType(MargaKhojApp), findsOneWidget);
  });
}
