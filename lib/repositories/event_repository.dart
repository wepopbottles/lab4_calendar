import '../models/event.dart';

class EventRepository {
  final List<Event> _events = [];

  List<Event> getByDate(DateTime date) {
    final result = _events.where((e) => isSameDay(e.date, date)).toList();
    result.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return result;
  }

  void add(Event event) {
    _events.add(event);
  }

  void update(Event newEvent) {
    final index = _events.indexWhere((e) => e.id == newEvent.id);
    if (index != -1) {
      _events[index] = newEvent;
    }
  }

  void delete(int id) {
    _events.removeWhere((e) => e.id == id);
  }
}
