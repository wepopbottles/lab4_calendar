import 'package:flutter/material.dart';

import '../models/event.dart';

class EventFormScreen extends StatefulWidget {
  final Event? event;
  final DateTime date;

  const EventFormScreen({super.key, this.event, required this.date});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();

  late DateTime date;
  TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);
  EventCategory category = EventCategory.work;

  @override
  void initState() {
    super.initState();

    date = widget.date;

    final event = widget.event;
    if (event != null) {
      titleController.text = event.title;
      date = event.date;
      startTime = event.startTime;
      endTime = event.endTime;
      category = event.category;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  Future<void> selectStartTime() =>
      _selectTime(startTime, (picked) => startTime = picked);

  Future<void> selectEndTime() =>
      _selectTime(endTime, (picked) => endTime = picked);

  Future<void> _selectTime(
    TimeOfDay initialTime,
    ValueChanged<TimeOfDay> applyTime,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null && mounted) {
      setState(() => applyTime(picked));
    }
  }

  void saveEvent() {
    if (!formKey.currentState!.validate()) return;

    final start = startTime.hour * 60 + startTime.minute;
    final end = endTime.hour * 60 + endTime.minute;
    if (end <= start) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Время окончания должно быть позже начала'),
        ),
      );
      return;
    }

    final event = Event(
      id: widget.event?.id ?? DateTime.now().millisecondsSinceEpoch,
      title: titleController.text.trim(),
      date: date,
      startTime: startTime,
      endTime: endTime,
      category: category,
    );

    Navigator.pop(context, event);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.event != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактирование события' : 'Новое событие'),
      ),

      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTitleField(),
            const SizedBox(height: 16),
            _buildScheduleFields(),
            const SizedBox(height: 8),
            _buildCategoryPicker(),
            const SizedBox(height: 24),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: titleController,
      decoration: const InputDecoration(
        labelText: 'Название события',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Введите название события';
        }
        return null;
      },
    );
  }

  Widget _buildScheduleFields() {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_today),
          title: Text('Дата: ${formatDate(date)}'),
          onTap: selectDate,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.access_time),
          title: Text('Начало: ${formatTime(startTime)}'),
          onTap: selectStartTime,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.access_time_filled),
          title: Text('Окончание: ${formatTime(endTime)}'),
          onTap: selectEndTime,
        ),
      ],
    );
  }

  Widget _buildCategoryPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Категория'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final option in EventCategory.values)
              ChoiceChip(
                label: Text(option.label),
                selected: category == option,
                selectedColor: option.color.shade100,
                onSelected: (selected) {
                  setState(() {
                    category = option;
                  });
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: saveEvent,
        child: const Text('Сохранить'),
      ),
    );
  }
}
