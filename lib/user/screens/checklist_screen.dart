import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../providers/checklist_provider.dart';
import '../providers/event_provider.dart';
import '../services/checklist_api_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'chat_screen.dart';
import 'event_flow_home_screen.dart';
import 'profile_screen.dart';

const bool _skipChecklistBackend = bool.fromEnvironment(
  'SKIP_CHECKLIST_BACKEND',
  defaultValue: false,
);
const bool _skipCreateEventBackend = bool.fromEnvironment(
  'SKIP_CREATE_EVENT_BACKEND',
  defaultValue: false,
);

class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key, this.eventName = 'Your Event'});

  final String eventName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(checklistTasksProvider);
    final completed = tasks.where((task) => task.isCompleted).length;
    final total = tasks.length;
    final percent = total == 0 ? 0.0 : completed / total;
    final eventDate = ref.watch(activeEventProvider)?.eventDate;

    final pending = tasks.where((t) => !t.isCompleted).toList();
    final done = tasks.where((t) => t.isCompleted).toList();
    final groups = _groupByCategory(pending);

    void toggle(ChecklistTask task, bool value) => _toggleTask(ref, task, value);
    void remove(ChecklistTask task) => _deleteTask(ref, task);

    return Scaffold(
      backgroundColor: context.palette.eventPageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _ChecklistHeader(title: eventName),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    children: [
                      _ProgressHero(
                        completed: completed,
                        total: total,
                        percent: percent,
                        eventDate: eventDate,
                      ),
                      const SizedBox(height: 22),
                      if (total == 0)
                        const _EmptyChecklistCard()
                      else if (pending.isEmpty)
                        _AllDoneCard(count: done.length)
                      else
                        for (final group in groups) ...[
                          _CategorySection(
                            categoryKey: group.key,
                            tasks: group.tasks,
                            onToggle: toggle,
                            onDelete: remove,
                          ),
                          const SizedBox(height: 18),
                        ],
                      const SizedBox(height: 4),
                      _AddTaskButton(
                        onPressed: () => _showAddTaskSheet(context, ref),
                      ),
                      if (done.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        _CompletedSection(
                          tasks: done,
                          onToggle: toggle,
                          onDelete: remove,
                        ),
                      ],
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _ChecklistBottomNav(),
    );
  }

  void _toggleTask(WidgetRef ref, ChecklistTask task, bool isCompleted) {
    final updatedTasks = [
      for (final current in ref.read(checklistTasksProvider))
        if (current.id == task.id)
          current.copyWith(isCompleted: isCompleted)
        else
          current,
    ];
    ref.read(checklistTasksProvider.notifier).state = [
      ...updatedTasks.where((task) => !task.isCompleted),
      ...updatedTasks.where((task) => task.isCompleted),
    ];
  }

  void _deleteTask(WidgetRef ref, ChecklistTask task) {
    ref.read(checklistTasksProvider.notifier).state = [
      for (final current in ref.read(checklistTasksProvider))
        if (current.id != task.id) current,
    ];
  }

  Future<void> _showAddTaskSheet(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTaskSheet(eventName: eventName),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.palette.eventBackground,
      child: Column(
        children: [
          SizedBox(
            height: 58,
            child: Row(
              children: [
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: context.palette.eventBlack,
                ),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineMd(
                      color: context.palette.eventBlack,
                    ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
                  ),
                ),
                IconButton(
                  tooltip: 'More',
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (sheetContext) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: Icon(Icons.help_outline_rounded, color: sheetContext.palette.eventPrimary),
                            title: const Text('Help & Support'),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              Navigator.of(context).pushNamed('/help-center');
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.more_vert_rounded),
                  color: context.palette.eventBlack,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Divider(height: 1, color: context.palette.eventBorder),
        ],
      ),
    );
  }
}

// ── Checklist categories ────────────────────────────────────────────────────

/// A planning category with its icon and a decorative accent colour (readable
/// on both light and dark surfaces). Tasks are grouped by these.
class _ChecklistCategory {
  const _ChecklistCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

const List<_ChecklistCategory> _checklistCategories = [
  _ChecklistCategory('Venue', Icons.domain_rounded, Color(0xFF2C86A0)),
  _ChecklistCategory('Food', Icons.restaurant_rounded, Color(0xFFDE7F3C)),
  _ChecklistCategory('Photo', Icons.photo_camera_rounded, Color(0xFF7C79D6)),
  _ChecklistCategory('Style', Icons.local_florist_rounded, Color(0xFFD46A9A)),
  _ChecklistCategory('Guests', Icons.groups_rounded, Color(0xFF3D9BCD)),
  _ChecklistCategory('Details', Icons.event_note_rounded, Color(0xFF6F8B84)),
];

_ChecklistCategory _categoryFor(String label) => _checklistCategories
    .firstWhere((c) => c.label == label, orElse: () => _checklistCategories.last);

class _CategoryGroup {
  _CategoryGroup(this.key, this.tasks);
  final String key;
  final List<ChecklistTask> tasks;
}

/// Groups pending tasks by category (in canonical order), each sorted by due
/// date; anything with an unknown category falls into Details.
List<_CategoryGroup> _groupByCategory(List<ChecklistTask> tasks) {
  final known = _checklistCategories.map((c) => c.label).toSet();
  final result = <_CategoryGroup>[];
  for (final cat in _checklistCategories) {
    final group = tasks.where((t) => t.category == cat.label).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (group.isNotEmpty) result.add(_CategoryGroup(cat.label, group));
  }
  final other = tasks.where((t) => !known.contains(t.category)).toList();
  if (other.isNotEmpty) {
    final details = result.where((g) => g.key == 'Details');
    if (details.isNotEmpty) {
      details.first.tasks.addAll(other);
    } else {
      result.add(_CategoryGroup('Details', other));
    }
  }
  return result;
}

String _countdownLabel(DateTime date) {
  final days = DateUtils.dateOnly(
    date,
  ).difference(DateUtils.dateOnly(DateTime.now())).inDays;
  if (days > 1) return '$days days to go';
  if (days == 1) return 'Tomorrow';
  if (days == 0) return 'Event day!';
  return 'Event has passed';
}

// ── Progress hero ────────────────────────────────────────────────────────────

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({
    required this.completed,
    required this.total,
    required this.percent,
    this.eventDate,
  });

  final int completed;
  final int total;
  final double percent;
  final DateTime? eventDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.palette.eventPrimary, context.palette.eventPrimaryLight],
        ),
        boxShadow: [
          BoxShadow(
            color: context.palette.eventShadow,
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR CHECKLIST',
                  style: AppTextStyles.labelSm(color: context.palette.eventSoftText)
                      .copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.4),
                ),
                const SizedBox(height: 8),
                Text(
                  total == 0 ? 'No tasks yet' : '$completed of $total done',
                  style: AppTextStyles.headlineLg(color: AppColors.onPrimary).copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                if (eventDate != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.event_rounded, size: 15, color: AppColors.onPrimary),
                        const SizedBox(width: 6),
                        Text(
                          _countdownLabel(eventDate!),
                          style: AppTextStyles.labelSm(color: AppColors.onPrimary)
                              .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          _ProgressRing(percent: percent),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 78,
            height: 78,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 7,
              valueColor: AlwaysStoppedAnimation(
                AppColors.onPrimary.withValues(alpha: 0.22),
              ),
            ),
          ),
          SizedBox(
            width: 78,
            height: 78,
            child: CircularProgressIndicator(
              value: percent.clamp(0, 1),
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.transparent,
              valueColor: const AlwaysStoppedAnimation(AppColors.onPrimary),
            ),
          ),
          Text(
            '${(percent * 100).round()}%',
            style: AppTextStyles.labelMd(color: AppColors.onPrimary)
                .copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
          ),
        ],
      ),
    );
  }
}

// ── Category section + task tile ─────────────────────────────────────────────

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.categoryKey,
    required this.tasks,
    required this.onToggle,
    required this.onDelete,
  });

  final String categoryKey;
  final List<ChecklistTask> tasks;
  final void Function(ChecklistTask, bool) onToggle;
  final void Function(ChecklistTask) onDelete;

  @override
  Widget build(BuildContext context) {
    final cat = _categoryFor(categoryKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: cat.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadius.dflt),
              ),
              child: Icon(cat.icon, size: 17, color: cat.color),
            ),
            const SizedBox(width: 10),
            Text(
              cat.label.toUpperCase(),
              style: AppTextStyles.labelSm(color: context.palette.eventBlack)
                  .copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.1),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: context.palette.eventMutedBackground,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '${tasks.length}',
                style: AppTextStyles.labelSm(color: context.palette.eventMutedForeground)
                    .copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final task in tasks) ...[
          _TaskTile(
            task: task,
            onToggle: (v) => onToggle(task, v),
            onDelete: () => onDelete(task),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final ChecklistTask task;
  final void Function(bool) onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cat = _categoryFor(task.category);
    final done = task.isCompleted;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: done
            ? context.palette.eventMutedBackground
            : context.palette.eventBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.palette.eventBorder),
        boxShadow: done
            ? null
            : [
                BoxShadow(
                  color: context.palette.eventShadow,
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _CheckDot(done: done, color: cat.color, icon: cat.icon, onTap: () => onToggle(!done)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.name,
                      style: AppTextStyles.labelMd(
                        color: done
                            ? context.palette.eventMutedForeground
                            : context.palette.eventBlack,
                      ).copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: context.palette.eventMutedForeground,
                      ),
                    ),
                    if (!done) ...[
                      const SizedBox(height: 5),
                      _UrgencyChip(due: task.dueDate),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete task',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: const Icon(Icons.close_rounded, size: 18),
                color: context.palette.eventMutedForeground,
              ),
            ],
          ),
          if (!done) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: FilledButton.icon(
                onPressed: () => onToggle(true),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Complete'),
                style: FilledButton.styleFrom(
                  backgroundColor: cat.color.withValues(alpha: 0.14),
                  foregroundColor: cat.color,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  textStyle: AppTextStyles.labelMd(color: cat.color)
                      .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 34,
              child: TextButton.icon(
                onPressed: () => onToggle(false),
                icon: const Icon(Icons.undo_rounded, size: 16),
                label: const Text('Undo'),
                style: TextButton.styleFrom(
                  foregroundColor: context.palette.eventMutedForeground,
                  textStyle: AppTextStyles.labelSm(
                    color: context.palette.eventMutedForeground,
                  ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CheckDot extends StatelessWidget {
  const _CheckDot({
    required this.done,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final bool done;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: done,
      label: done ? 'Mark task not done' : 'Mark task done',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: done ? color : color.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: done ? null : Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
          ),
          child: Icon(
            done ? Icons.check_rounded : icon,
            size: 20,
            color: done ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}

class _UrgencyChip extends StatelessWidget {
  const _UrgencyChip({required this.due});

  final DateTime due;

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.dateOnly(
      due,
    ).difference(DateUtils.dateOnly(DateTime.now())).inDays;

    late final String label;
    late final Color color;
    late final IconData icon;
    if (days < 0) {
      label = '${-days}d overdue';
      color = const Color(0xFFE5484D);
      icon = Icons.error_outline_rounded;
    } else if (days == 0) {
      label = 'Due today';
      color = const Color(0xFFE08A2E);
      icon = Icons.today_rounded;
    } else if (days <= 7) {
      label = 'Due in ${days}d';
      color = const Color(0xFFE08A2E);
      icon = Icons.schedule_rounded;
    } else {
      label = 'Due ${DateFormat.MMMd().format(due)}';
      color = context.palette.eventMutedForeground;
      icon = Icons.event_outlined;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.labelSm(color: color)
              .copyWith(fontWeight: FontWeight.w700, letterSpacing: 0),
        ),
      ],
    );
  }
}

// ── Completed / empty / celebration ──────────────────────────────────────────

class _CompletedSection extends StatefulWidget {
  const _CompletedSection({
    required this.tasks,
    required this.onToggle,
    required this.onDelete,
  });

  final List<ChecklistTask> tasks;
  final void Function(ChecklistTask, bool) onToggle;
  final void Function(ChecklistTask) onDelete;

  @override
  State<_CompletedSection> createState() => _CompletedSectionState();
}

class _CompletedSectionState extends State<_CompletedSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, size: 18, color: context.palette.eventPrimary),
                const SizedBox(width: 8),
                Text(
                  'Completed (${widget.tasks.length})',
                  style: AppTextStyles.labelSm(color: context.palette.eventBlack)
                      .copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.1),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      color: context.palette.eventMutedForeground),
                ),
              ],
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 8),
          for (final task in widget.tasks) ...[
            _TaskTile(
              task: task,
              onToggle: (v) => widget.onToggle(task, v),
              onDelete: () => widget.onDelete(task),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
      decoration: BoxDecoration(
        color: context.palette.eventSelectedBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.palette.eventBorder),
      ),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 10),
          Text(
            'All caught up!',
            style: AppTextStyles.headlineMd(color: context.palette.eventBlack)
                .copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
          ),
          const SizedBox(height: 6),
          Text(
            'All $count tasks are done. Add another if something comes up.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd(color: context.palette.eventMutedForeground),
          ),
        ],
      ),
    );
  }
}

class _EmptyChecklistCard extends StatelessWidget {
  const _EmptyChecklistCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
      decoration: BoxDecoration(
        color: context.palette.eventMutedBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Icon(Icons.checklist_rounded, size: 36, color: context.palette.eventMutedForeground),
          const SizedBox(height: 10),
          Text(
            'No tasks yet',
            style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                .copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first task to start planning.',
            style: AppTextStyles.bodyMd(color: context.palette.eventMutedForeground),
          ),
        ],
      ),
    );
  }
}

class _CategoryPickChip extends StatelessWidget {
  const _CategoryPickChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final _ChecklistCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.full),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? category.color.withValues(alpha: 0.16)
              : context.palette.eventMutedBackground,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected ? category.color : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: 15, color: category.color),
            const SizedBox(width: 6),
            Text(
              category.label,
              style: AppTextStyles.labelSm(
                color: selected ? category.color : context.palette.eventBlack,
              ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTaskButton extends StatelessWidget {
  const _AddTaskButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: AppColors.outlineVariant,
            radius: AppRadius.lg,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: context.palette.eventMutedBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    size: 21,
                    color: context.palette.eventBlack,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  context.tr('checklist.add_task'),
                  style: AppTextStyles.labelMd(
                    color: context.palette.eventBlack,
                  ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddTaskSheet extends ConsumerStatefulWidget {
  const _AddTaskSheet({required this.eventName});

  final String eventName;

  @override
  ConsumerState<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<_AddTaskSheet> {
  final _taskController = TextEditingController();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  String _category = 'Details';
  var _isSubmitting = false;

  bool get _useLocalChecklistData =>
      _skipChecklistBackend || _skipCreateEventBackend;

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    final name = _taskController.text.trim();
    if (name.isEmpty) {
      _showMessage(context.tr('checklist.task_required'));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final created = _useLocalChecklistData
          ? ChecklistTask.local(name: name, dueDate: _dueDate, category: _category)
          : await ref
                .read(checklistApiServiceProvider)
                .createTask(
                  CreateChecklistTaskRequest(
                    eventName: widget.eventName,
                    name: name,
                    dueDate: _dueDate,
                  ),
                );
      // Keep the category the user picked even when the backend echoes a task
      // without one.
      final task = created.copyWith(category: _category);

      final existingTasks = ref.read(checklistTasksProvider);
      ref.read(checklistTasksProvider.notifier).state = [
        ...existingTasks.where((task) => !task.isCompleted),
        task,
        ...existingTasks.where((task) => task.isCompleted),
      ];

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: context.palette.eventBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.palette.eventBorder,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('checklist.add_task'),
                style: AppTextStyles.headlineMd(
                  color: context.palette.eventBlack,
                ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _taskController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: context.tr('checklist.task_name_hint'),
                  filled: true,
                  fillColor: context.palette.eventMutedBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'Category',
                  style: AppTextStyles.labelSm(color: context.palette.eventMutedForeground)
                      .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in _checklistCategories)
                    _CategoryPickChip(
                      category: cat,
                      selected: _category == cat.label,
                      onTap: () => setState(() => _category = cat.label),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(_formatDate(context, _dueDate)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.palette.eventBlack,
                  side: BorderSide(color: context.palette.eventBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: AppColors.onPrimary,
                            strokeWidth: 2.2,
                          ),
                        )
                      : const Icon(Icons.add_task_rounded),
                  label: Text(
                    _isSubmitting
                        ? context.tr('checklist.adding')
                        : context.tr('checklist.create_task'),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: context.palette.eventPrimary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    textStyle: AppTextStyles.labelMd(
                      color: AppColors.onPrimary,
                    ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistBottomNav extends StatelessWidget {
  const _ChecklistBottomNav();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
        decoration: BoxDecoration(
          color: context.palette.eventBackground,
          border: Border(top: BorderSide(color: context.palette.eventBorder)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _BottomNavItem(
              icon: Icons.home_rounded,
              label: context.tr('nav.home'),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const EventFlowHomeScreen(),
                  ),
                );
              },
            ),
            _BottomNavItem(
              icon: Icons.chat_bubble_rounded,
              label: context.tr('nav.chat'),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                );
              },
            ),
            _BottomNavItem(
              icon: Icons.fact_check_rounded,
              label: context.tr('nav.checklist'),
              active: true,
            ),
            _BottomNavItem(
              icon: Icons.person_rounded,
              label: context.tr('nav.profile'),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? context.palette.eventPrimary
        : context.palette.eventMutedForeground;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active
                    ? context.palette.eventSelectedBackground
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm(color: color).copyWith(
                fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 7.0;
      const gap = 5.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

String _formatDate(BuildContext context, DateTime date) {
  final localeName = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(localeName).format(date);
}
