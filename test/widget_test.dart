
import 'package:flutter_test/flutter_test.dart';
import 'package:mobileeventkampus/main.dart';

void main() {
  testWidgets('Halaman Login EventKampus tampil',
      (WidgetTester tester) async {
    await tester.pumpWidget(const EventKampusApp());

    expect(find.text('EventKampus'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
