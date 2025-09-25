// Test básico para la aplicación de Diario de Humor

import 'package:flutter_test/flutter_test.dart';

import 'package:mood_diary/main.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    // Construir la app y verificar que no crashee
    await tester.pumpWidget(const MoodDiaryApp());

    // Verificar que la app se carga correctamente
    expect(find.text('Diario de Humor'), findsOneWidget);
  });
}
