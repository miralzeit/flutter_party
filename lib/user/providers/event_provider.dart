import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/event_api_service.dart';

final eventApiServiceProvider = Provider<EventApiService>((ref) {
  return EventApiService();
});

class ActiveEvent {
  const ActiveEvent({
    required this.eventType,
    required this.eventName,
    required this.eventDate,
    required this.location,
    this.completedTasks = 0,
    this.totalTasks = 0,
  });

  final String eventType;
  final String eventName;
  final DateTime eventDate;
  final String location;
  final int completedTasks;
  final int totalTasks;
}

/// Seeded with a sample event (demo mode) so the home hero, profile summary
/// and checklist render with real content instead of empty states.
final activeEventProvider = StateProvider<ActiveEvent?>(
  (ref) => ActiveEvent(
    eventType: 'Wedding',
    eventName: "Sarah & Omar's Wedding",
    eventDate: DateTime(2026, 9, 12),
    location: 'The Grand Hall, Bethlehem',
    completedTasks: 4,
    totalTasks: 6,
  ),
);
