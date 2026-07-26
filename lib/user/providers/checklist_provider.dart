import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/checklist_api_service.dart';

final checklistApiServiceProvider = Provider<ChecklistApiService>((ref) {
  return ChecklistApiService();
});

/// The customer's checklist. Starts empty — tasks come from the checklist
/// endpoint, or from the ones the customer adds themselves.
final checklistTasksProvider = StateProvider<List<ChecklistTask>>(
  (ref) => const [],
);
