import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_brutalist/main.dart';
import 'package:sudoku_brutalist/screens/splash_screen.dart';

void main() {
  testWidgets('Sudoku app launches successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SudokuApp());

    expect(find.byType(SudokuApp), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);

    // Allow the splash screen animation to progress.
    await tester.pump(const Duration(milliseconds: 200));
  });
}