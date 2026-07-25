import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/event_api_service.dart';

final eventApiServiceProvider = Provider<EventApiService>((ref) {
  return EventApiService();
});

class ActiveEvent {
  ActiveEvent({
    String? id,
    required this.eventType,
    required this.eventName,
    required this.eventDate,
    required this.location,
    this.completedTasks = 0,
    this.totalTasks = 0,
  }) : id = id ??
            'evt_${eventName.hashCode}_${eventDate.millisecondsSinceEpoch}';

  final String id;
  final String eventType;
  final String eventName;
  final DateTime eventDate;
  final String location;
  final int completedTasks;
  final int totalTasks;

  ActiveEvent copyWith({
    String? eventType,
    String? eventName,
    DateTime? eventDate,
    String? location,
    int? completedTasks,
    int? totalTasks,
  }) {
    return ActiveEvent(
      id: id,
      eventType: eventType ?? this.eventType,
      eventName: eventName ?? this.eventName,
      eventDate: eventDate ?? this.eventDate,
      location: location ?? this.location,
      completedTasks: completedTasks ?? this.completedTasks,
      totalTasks: totalTasks ?? this.totalTasks,
    );
  }
}

/// All of the customer's events. Was a single hardcoded event; now a list, so
/// a user can plan a wedding and a graduation side by side (and it unblocks the
/// event-planner / corporate segment).
class EventsNotifier extends StateNotifier<List<ActiveEvent>> {
  EventsNotifier() : super(_seed);

  void addEvent(ActiveEvent event) {
    state = [...state, event];
  }

  void removeEvent(String eventId) {
    state = state.where((e) => e.id != eventId).toList();
  }

  static final List<ActiveEvent> _seed = [
    ActiveEvent(
      id: 'evt_seed_wedding',
      eventType: 'Wedding',
      eventName: "Sarah & Omar's Wedding",
      eventDate: DateTime(2026, 9, 12),
      location: 'The Grand Hall, Bethlehem',
      completedTasks: 4,
      totalTasks: 6,
    ),
  ];
}

final eventsProvider =
    StateNotifierProvider<EventsNotifier, List<ActiveEvent>>((ref) {
  return EventsNotifier();
});

/// The id of the event currently in focus across the app (home hero,
/// checklist). Null means "use the first event".
final activeEventIdProvider = StateProvider<String?>((ref) => null);

/// The currently focused event, derived from [eventsProvider] and
/// [activeEventIdProvider]. Kept as the same `ActiveEvent?` shape the screens
/// already watch, so multi-event support didn't require touching every reader.
final activeEventProvider = Provider<ActiveEvent?>((ref) {
  final events = ref.watch(eventsProvider);
  if (events.isEmpty) return null;
  final id = ref.watch(activeEventIdProvider);
  return events.firstWhere(
    (event) => event.id == id,
    orElse: () => events.first,
  );
});
