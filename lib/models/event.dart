import 'package:flutter/material.dart';

const categoryNames = ['Работа', 'Учёба', 'Личное', 'Другое'];
const categoryColors = [
  Colors.blue,
  Colors.green,
  Colors.orange,
  Colors.purple,
];

class Event {
  final int id;
  String title;
  DateTime date; 
  TimeOfDay startTime;
  TimeOfDay endTime;
  int category; 

  Event({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.category = 0,
  });

  int get startMinutes => startTime.hour * 60 + startTime.minute;
  int get endMinutes => endTime.hour * 60 + endTime.minute;
}


bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

String formatTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}