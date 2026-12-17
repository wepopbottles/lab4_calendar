import '../models/event.dart';

class EventRepository {
  final List<Event> events = [];

  List<Event> getByDate(DateTime date) {
    final result = events.where((e) => isSameDay(e.date, date)).toList();
    result.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return result;
  }

  void add(Event event) {
    events.add(event);
  }

  void update(Event newEvent) {
    final index = events.indexWhere((e) => e.id == newEvent.id);
    if (index != -1) {
      events[index] = newEvent;
    }
  }

  void delete(int id) {
    events.removeWhere((e) => e.id == id);
  }
}