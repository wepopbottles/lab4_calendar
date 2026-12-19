import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4_calendar/models/event.dart';
import 'package:lab4_calendar/repositories/event_repository.dart';
import 'package:lab4_calendar/state/calendar_state.dart';

void main() {
  test('editing replaces the event by ID and moves it to the new date', () {
    final state = CalendarState(EventRepository());
    final original = Event(
      id: 1,
      title: 'Встреча',
      date: DateTime(2026, 1, 1),
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
    );
    state.addEvent(original);

    final edited = Event(
      id: original.id,
      title: 'Перенесённая встреча',
      date: DateTime(2026, 1, 2),
      startTime: const TimeOfDay(hour: 11, minute: 0),
      endTime: const TimeOfDay(hour: 12, minute: 0),
      category: EventCategory.personal,
    );
    state.updateEvent(edited);

    expect(state.eventsForDate(original.date), isEmpty);
    expect(state.eventsForDate(edited.date), [edited]);
    expect(state.selectedDate, edited.date);
    expect(original.title, 'Встреча');
    expect(original.startMinutes, 540);
    expect(original.category, EventCategory.work);
  });
}
