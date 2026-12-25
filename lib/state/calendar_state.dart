import '../models/event.dart';
import '../repositories/event_repository.dart';

class CalendarState {
  final EventRepository _repository;

  late DateTime _selectedDate;
  late DateTime _shownMonth;

  DateTime get selectedDate => _selectedDate;
  DateTime get shownMonth => _shownMonth;

  CalendarState(this._repository) {
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _shownMonth = DateTime(now.year, now.month);
  }

  List<Event> get selectedEvents => eventsForDate(_selectedDate);

  List<Event> eventsForDate(DateTime date) => _repository.getByDate(date);

  void selectDate(DateTime date) {
    _selectedDate = date;
    _shownMonth = DateTime(date.year, date.month);
  }

  void changeMonth(int step) {
    _shownMonth = DateTime(_shownMonth.year, _shownMonth.month + step);

    final now = DateTime.now();

    if (_shownMonth.year == now.year && _shownMonth.month == now.month) {
      _selectedDate = DateTime(now.year, now.month, now.day);
    } else {
      _selectedDate = _shownMonth;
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
