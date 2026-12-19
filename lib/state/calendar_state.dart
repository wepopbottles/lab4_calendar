import '../models/event.dart';
import '../repositories/event_repository.dart';

class CalendarState {
  final EventRepository _repository;

  late DateTime selectedDate; 
  late DateTime shownMonth; 

  CalendarState(this._repository) {
    final now = DateTime.now();
    selectedDate = DateTime(now.year, now.month, now.day);
    shownMonth = DateTime(now.year, now.month);
  }

  List<Event> get selectedEvents => eventsForDate(selectedDate);

  List<Event> eventsForDate(DateTime date) => _repository.getByDate(date);

  void selectDate(DateTime date) {
    selectedDate = date;
    shownMonth = DateTime(date.year, date.month);
  }

  void changeMonth(int step) {
    
    shownMonth = DateTime(shownMonth.year, shownMonth.month + step);

    final now = DateTime.now();
    
    if (shownMonth.year == now.year && shownMonth.month == now.month) {
      selectedDate = DateTime(now.year, now.month, now.day);
    } else {
      selectedDate = shownMonth;
    }
  }

  void addEvent(Event event) {
    _repository.add(event);
    selectDate(event.date);
  }

  void updateEvent(Event event) {
    _repository.update(event);
    selectDate(event.date);
  }

  void deleteEvent(int id) {
    _repository.delete(id);
  }
}