import 'package:flutter/material.dart';

import '../models/event.dart';
import '../repositories/event_repository.dart';
import '../state/calendar_state.dart';
import 'event_form_screen.dart';

const monthNames = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь',
];

const weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late CalendarState state;

  Future<void> selectYear() async {
    final currentYear = state.shownMonth.year;

    final selectedYear = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Выберите год'),
          children: [
            for (rm -rf .gitint year = currentYear - 10; year <= currentYear + 10; year++)
              SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(context, year);
                },
                child: Text('$year'),
              ),
          ],
        );
      },
    );

    if (selectedYear == null) return;

    setState(() {
      state.shownMonth = DateTime(selectedYear, state.shownMonth.month);

      state.selectDate(state.shownMonth);
    });
  }

  Future<void> selectMonth() async {
    final selectedMonth = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Выберите месяц'),
          children: [
            for (int i = 0; i < monthNames.length; i++)
              SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(context, i + 1);
                },
                child: Text(monthNames[i]),
              ),
          ],
        );
      },
    );

    if (selectedMonth == null) return;

    setState(() {
      state.shownMonth = DateTime(state.shownMonth.year, selectedMonth);

      state.selectDate(state.shownMonth);
    });
  }

  @override
  void initState() {
    super.initState();
    state = CalendarState(EventRepository());
  }

  Future<void> openForm([Event? event]) async {
    final result = await Navigator.push<Event>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EventFormScreen(event: event, date: state.selectedDate),
      ),
    );

    if (result == null) return;

    setState(() {
      if (event == null) {
        state.addEvent(result);
      } else {
        state.updateEvent(result);
      }
    });
  }

  void deleteEvent(int id) {
    setState(() {
      state.deleteEvent(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final events = state.selectedEvents;

    return Scaffold(
      appBar: AppBar(title: const Text('Календарь'), centerTitle: true),

      body: ListView(
        children: [
          monthHeader(),
          weekDaysRow(),
          monthGrid(),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'События на ${formatDate(state.selectedDate)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Событий нет'),
            ),
          for (final event in events) eventCard(event),
          const SizedBox(height: 80),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget monthHeader() {
    final month = state.shownMonth;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                state.changeMonth(-1);
              });
            },
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: selectMonth,
                child: Text(
                  monthNames[month.month - 1],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              TextButton(
                onPressed: selectYear,
                child: Text(
                  '${month.year}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                state.changeMonth(1);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget weekDaysRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          for (final name in weekDays)
            Expanded(child: Center(child: Text(name))),
        ],
      ),
    );
  }

  Widget monthGrid() {
    final month = state.shownMonth;

    final offset = DateTime(month.year, month.month, 1).weekday - 1;

    final daysCount = DateTime(month.year, month.month + 1, 0).day;

    final cells = <Widget>[];

    for (var i = 0; i < offset; i++) {
      cells.add(const SizedBox());
    }

    for (var day = 1; day <= daysCount; day++) {
      cells.add(dayCell(DateTime(month.year, month.month, day)));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: cells,
      ),
    );
  }

  Widget dayCell(DateTime date) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = isSameDay(date, state.selectedDate);
    final isToday = isSameDay(date, DateTime.now());
    final events = state.repository.getByDate(date);

    return InkWell(
      onTap: () {
        setState(() {
          state.selectDate(date);
        });
      },
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : null,
          border: (isToday && !isSelected)
              ? Border.all(color: colors.primary)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(color: isSelected ? colors.onPrimary : null),
            ),
            const SizedBox(height: 2),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final event in events.take(3))
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: categoryColors[event.category],
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget eventCard(Event event) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        leading: Icon(
          Icons.circle,
          size: 16,
          color: categoryColors[event.category],
        ),
        title: Text(event.title),
        subtitle: Text(
          '${formatTime(event.startTime)} – ${formatTime(event.endTime)}'
          ' · ${categoryNames[event.category]}',
        ),
        onTap: () => openForm(event),
        trailing: IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () => deleteEvent(event.id),
        ),
      ),
    );
  }
}
