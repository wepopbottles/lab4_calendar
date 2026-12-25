import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4_calendar/models/event.dart';
import 'package:lab4_calendar/repositories/event_repository.dart';
import 'package:lab4_calendar/state/calendar_state.dart';

class _RepositoryMock extends EventRepository {
  final calls = <(String, Object)>[];
  final eventsByDate = <DateTime, List<Event>>{};

  @override
  List<Event> getByDate(DateTime date) {
    calls.add(('getByDate', date));
    return eventsByDate[date] ?? [];
  }

  @override
  void add(Event event) => calls.add(('add', event));

  @override
  void update(Event event) => calls.add(('update', event));

  @override
  void delete(int id) => calls.add(('delete', id));
}

Event _event(DateTime date) => Event(
  id: 17,
  title: 'Встреча',
  date: date,
  startTime: const TimeOfDay(hour: 9, minute: 0),
  endTime: const TimeOfDay(hour: 10, minute: 0),
);

void main() {
  late _RepositoryMock repository;
  late CalendarState state;

  setUp(() {
    repository = _RepositoryMock();
    state = CalendarState(repository);
  });

  test('starts on today in the current month without repository calls', () {
    final now = DateTime.now();

    expect(state.selectedDate, DateTime(now.year, now.month, now.day));
    expect(state.shownMonth, DateTime(now.year, now.month));
    expect(repository.calls, isEmpty);
  });

  test('selectDate synchronizes the month and selectedEvents reads once', () {
    final date = DateTime(2026, 8, 24);
    final event = _event(date);
    repository.eventsByDate[date] = [event];

    state.selectDate(date);

    expect(state.selectedDate, date);
    expect(state.shownMonth, DateTime(2026, 8));
    expect(repository.calls, isEmpty);
    expect(state.selectedEvents, [event]);
    expect(repository.calls, [('getByDate', date)]);
  });

  test('eventsForDate reads the explicit date once without selecting it', () {
    final selected = DateTime(2026, 8, 24);
    final other = DateTime(2026, 9, 3);
    final event = _event(other);
    state.selectDate(selected);
    repository.eventsByDate[other] = [event];

    expect(state.eventsForDate(other), [event]);
    expect(repository.calls, [('getByDate', other)]);
    expect(state.selectedDate, selected);
    expect(state.shownMonth, DateTime(2026, 8));
  });

  test(
    'moving across December selects the first day without repository calls',
    () {
      state.selectDate(DateTime(1999, 12, 31));

      state.changeMonth(1);

      expect(state.shownMonth, DateTime(2000, 1));
      expect(state.selectedDate, DateTime(2000, 1));
      expect(repository.calls, isEmpty);
    },
  );

  test(
    'returning to the current month selects today without repository calls',
    () {
      final today = state.selectedDate;
      state.selectDate(DateTime(today.year, today.month - 1, 15));

      state.changeMonth(1);

      expect(state.selectedDate, today);
      expect(state.shownMonth, DateTime(today.year, today.month));
      expect(repository.calls, isEmpty);
    },
  );

  test('adding an event writes once and selects its date and month', () {
    final event = _event(DateTime(2027, 2, 12));

    state.addEvent(event);

    expect(repository.calls, [('add', event)]);
    expect(state.selectedDate, event.date);
    expect(state.shownMonth, DateTime(2027, 2));
  });

  test('updating an event writes once and selects its new date and month', () {
    state.selectDate(DateTime(2027, 2, 12));
    final moved = _event(DateTime(2027, 3, 10));

    state.updateEvent(moved);

    expect(repository.calls, [('update', moved)]);
    expect(state.selectedDate, moved.date);
    expect(state.shownMonth, DateTime(2027, 3));
  });

  test('deleting an event writes once and preserves the date and month', () {
    final date = DateTime(2027, 2, 12);
    state.selectDate(date);

    state.deleteEvent(17);

    expect(repository.calls, [('delete', 17)]);
    expect(state.selectedDate, date);
    expect(state.shownMonth, DateTime(2027, 2));
  });
}
