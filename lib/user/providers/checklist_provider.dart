import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/checklist_api_service.dart';

final checklistApiServiceProvider = Provider<ChecklistApiService>((ref) {
  return ChecklistApiService();
});

/// Seeded with sample tasks (demo mode) so the checklist renders populated.
final checklistTasksProvider = StateProvider<List<ChecklistTask>>(
  (ref) => [
    ChecklistTask(id: 'c1', name: 'Book the venue', category: 'Venue', dueDate: DateTime(2026, 4, 15), isCompleted: true),
    ChecklistTask(id: 'c2', name: 'Send invitations', category: 'Guests', dueDate: DateTime(2026, 5, 20), isCompleted: true),
    ChecklistTask(id: 'c3', name: 'Choose the menu', category: 'Food', dueDate: DateTime(2026, 6, 10), isCompleted: true),
    ChecklistTask(id: 'c4', name: 'Book the photographer', category: 'Photo', dueDate: DateTime(2026, 6, 25), isCompleted: true),
    ChecklistTask(id: 'c5', name: 'Order the cake', category: 'Food', dueDate: DateTime(2026, 7, 30), isCompleted: false),
    ChecklistTask(id: 'c6', name: 'Finalize seating plan', category: 'Guests', dueDate: DateTime(2026, 8, 28), isCompleted: false),
  ],
);
