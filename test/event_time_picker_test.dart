import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4_calendar/screens/event_form_screen.dart';

void main() {
  testWidgets('time pickers load and update their own values', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: EventFormScreen(date: DateTime(2026, 12, 18))),
    );

    Future<void> pickTime(
      String label,
      TimeOfDay initialTime,
      TimeOfDay? picked,
    ) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      final dialog = find.byType(TimePickerDialog);
      expect(tester.widget<TimePickerDialog>(dialog).initialTime, initialTime);
      Navigator.of(tester.element(dialog)).pop(picked);
      await tester.pumpAndSettle();
    }

    await pickTime(
      'Начало: 09:00',
      const TimeOfDay(hour: 9, minute: 0),
      const TimeOfDay(hour: 8, minute: 30),
    );
    expect(find.text('Начало: 08:30'), findsOneWidget);
    expect(find.text('Окончание: 10:00'), findsOneWidget);

    await pickTime(
      'Окончание: 10:00',
      const TimeOfDay(hour: 10, minute: 0),
      const TimeOfDay(hour: 11, minute: 45),
    );
    expect(find.text('Начало: 08:30'), findsOneWidget);
    expect(find.text('Окончание: 11:45'), findsOneWidget);

    await pickTime('Начало: 08:30', const TimeOfDay(hour: 8, minute: 30), null);
    await pickTime(
      'Окончание: 11:45',
      const TimeOfDay(hour: 11, minute: 45),
      null,
    );
    expect(find.text('Начало: 08:30'), findsOneWidget);
    expect(find.text('Окончание: 11:45'), findsOneWidget);
  });
}
