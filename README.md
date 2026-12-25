# Календарь событий

> **Лабораторная работа по дисциплине «Рефакторинг программного обеспечения»**

## Описание проекта

Flutter-приложение для просмотра календаря по месяцам и управления событиями. У события есть дата, время начала и окончания и категория. Цвет метки зависит от категории. События хранятся в памяти.

**Цель работы** — восстановить исходную архитектуру, выявить запахи кода и проверить поведение приложения до и после рефакторинга.

## Диаграммы классов

### Было

Все восемь классов приложения показаны по первому коммиту `b289398`. В исходной модели категория события хранится как индекс списков названий и цветов.

```mermaid
classDiagram
    direction TB
    class EntryPoint["main()"]
    class CalendarApp
    class CalendarScreen
    class CalendarScreenState["_CalendarScreenState"]
    class CalendarState
    class EventRepository
    class Event
    class EventFormScreen
    class EventFormScreenState["_EventFormScreenState"]

    EntryPoint ..> CalendarApp
    CalendarApp ..> CalendarScreen
    CalendarScreen ..> CalendarScreenState
    CalendarScreenState *-- CalendarState
    CalendarScreenState ..> EventRepository : события дня
    CalendarState --> EventRepository
    EventRepository --> Event
    CalendarScreenState ..> EventFormScreen
    EventFormScreen ..> EventFormScreenState
    EventFormScreenState ..> Event : результат формы
```

Экран передаёт сохранённое событие в `CalendarState`, а состояние обновляет репозиторий и выбранную дату. При построении ячейки дня экран также читает события из репозитория через состояние.

[Исходники диаграммы](https://github.com/wepopbottles/lab4_calendar/tree/b2893983d27d90bb0fae0b192f7fde23f12055ea/lib)

### Стало

Диаграмма показывает все восемь классов приложения и перечисление `EventCategory` на коммите `8387d51` из `final/refactored`.

```mermaid
classDiagram
    direction TB
    class EntryPoint["main()"]
    class CalendarApp
    class CalendarScreen
    class CalendarScreenState["_CalendarScreenState"]
    class CalendarState {
        -DateTime _selectedDate
        -DateTime _shownMonth
        +get selectedDate
        +get shownMonth
    }
    class EventRepository
    class Event {
        <<immutable>>
    }
    class EventCategory {
        <<enumeration>>
    }
    class EventFormScreen
    class EventFormScreenState["_EventFormScreenState"]

    EntryPoint ..> CalendarApp
    CalendarApp ..> CalendarScreen
    CalendarScreen ..> CalendarScreenState
    CalendarScreenState *-- CalendarState
    CalendarState --> EventRepository
    EventRepository --> Event
    CalendarScreenState ..> EventFormScreen
    EventFormScreen ..> EventFormScreenState
    EventFormScreenState ..> Event
    Event --> EventCategory
    EventFormScreenState ..> EventCategory
```

`CalendarState` хранит выбранную дату и отображаемый месяц в приватных полях `_selectedDate` и `_shownMonth`. Экран читает значения через геттеры `selectedDate` и `shownMonth`, а при выборе месяца или года вызывает `selectDate()`.

Экран запрашивает события дня через `CalendarState.eventsForDate()`. Состояние делегирует запрос репозиторию, который хранит список событий в приватном поле. Поля `Event` неизменяемы. При редактировании форма создаёт новый экземпляр, а репозиторий заменяет запись с тем же ID. Название и цвет события задаёт `EventCategory`. Форма строит свои части отдельными методами и использует общий метод выбора времени начала и окончания.

[Исходники итоговой системы](https://github.com/wepopbottles/lab4_calendar/tree/8387d51e7a2d031451390351eb6a846a75e6cd62/lib)

## Инструкция по запуску

### Требования

- Flutter SDK с Dart 3.13.7 или совместимой версией Dart 3
- Устройство, эмулятор или браузер из списка `flutter devices`

### Запуск

```bash
git clone https://github.com/wepopbottles/lab4_calendar.git
cd lab4_calendar
flutter pub get
flutter run
```

### Проверка

```bash
flutter test
flutter analyze
```
