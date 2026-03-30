import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_event.dart';
import '../../bloc/task/task_state.dart';
import '../../bloc/filter/filter_bloc.dart';
import '../../bloc/filter/filter_event.dart';
import '../../bloc/filter/filter_state.dart';
import '../../data/models/task_model.dart';
import '../widgets/task_card.dart';
import 'create_edit_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TaskModel> _applyFilters(
      List<TaskModel> tasks, FilterState filterState) {
    var filtered = tasks;
    if (filterState.searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) => t.title
          .toLowerCase()
          .contains(filterState.searchQuery.toLowerCase()))
          .toList();
    }
    if (filterState.statusFilter != null) {
      filtered = filtered
          .where((t) => t.status == filterState.statusFilter)
          .toList();
    }
    return filtered;
  }

  void _goToCreate() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, anim, __) =>
        const CreateEditTaskScreen(),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
              begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(
              parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  void _goToEdit(TaskModel task) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, anim, __) =>
            CreateEditTaskScreen(existingTask: task),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
              begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(
              parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: BlocConsumer<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskSaveSuccess) {
            context.read<TaskBloc>().add(LoadTasks());
          }
          if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade400,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        },
        builder: (context, taskState) {
          List<TaskModel> tasks = [];
          if (taskState is TaskLoaded) tasks = taskState.tasks;
          if (taskState is TaskSaving) tasks = taskState.currentTasks;
          if (taskState is TaskSaveSuccess) tasks = taskState.tasks;
          if (taskState is TaskError) tasks = taskState.previousTasks;

          final isLoading = taskState is TaskLoading;

          return BlocBuilder<FilterBloc, FilterState>(
            builder: (context, filterState) {
              final filtered = _applyFilters(tasks, filterState);

              // ✅ RefreshIndicator wraps the entire CustomScrollView
              return RefreshIndicator(
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: isDark
                    ? const Color(0xFF1C1C28)
                    : Colors.white,
                displacement: 60,
                onRefresh: () async {
                  context.read<TaskBloc>().add(LoadTasks());
                  // Wait for state to update
                  await Future.delayed(
                      const Duration(milliseconds: 800));
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // ── SliverAppBar (collapsible) ──
                    SliverAppBar(
                      expandedHeight: 100,
                      floating: true,
                      snap: true,
                      pinned: false,
                      backgroundColor: isDark
                          ? const Color(0xFF0F0F14)
                          : const Color(0xFFF5F5FA),
                      flexibleSpace: FlexibleSpaceBar(
                        titlePadding: const EdgeInsets.only(
                            left: 20, bottom: 14),
                        title: Text(
                          'My Tasks',
                          style: GoogleFonts.inter(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F0F14),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                    ),

                    // ── Task count summary ──
                    SliverToBoxAdapter(
                      child: _buildSummaryRow(tasks, isDark),
                    ),

                    // ── Search + Filter ──
                    SliverToBoxAdapter(
                      child: _buildSearchFilter(filterState, isDark),
                    ),

                    // ── Loading ──
                    if (isLoading)
                      const SliverFillRemaining(
                        child: Center(
                            child: CircularProgressIndicator()),
                      )
                    // ── Empty state ──
                    else if (filtered.isEmpty)
                      SliverFillRemaining(
                        child: _buildEmptyState(
                            filterState, isDark),
                      )
                    // ── Task list ──
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                            16, 0, 16, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                                (_, index) => Padding(
                              padding:
                              const EdgeInsets.only(bottom: 10),
                              child: TaskCard(
                                task: filtered[index],
                                onTap: () =>
                                    _goToEdit(filtered[index]),
                                onDelete: () => _showDeleteDialog(
                                    filtered[index]),
                              ),
                            ),
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToCreate,
        icon: const Icon(Icons.add_rounded, size: 22),
        label: Text(
          'New Task',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        elevation: 4,
      ),
    );
  }

  // ── Summary row: Total / Done / Pending counts ──
  Widget _buildSummaryRow(List<TaskModel> tasks, bool isDark) {
    final done = tasks.where((t) => t.status == 'Done').length;
    final inProgress =
        tasks.where((t) => t.status == 'In Progress').length;
    final todo = tasks.where((t) => t.status == 'To-Do').length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          _summaryChip('${tasks.length} Total', const Color(0xFF6366F1),
              isDark),
          const SizedBox(width: 8),
          _summaryChip('$todo To-Do', const Color(0xFF8B5CF6), isDark),
          const SizedBox(width: 8),
          _summaryChip(
              '$inProgress Active', const Color(0xFFF59E0B), isDark),
          const SizedBox(width: 8),
          _summaryChip(
              '$done Done', const Color(0xFF10B981), isDark),
        ],
      ),
    );
  }

  Widget _summaryChip(String label, Color color, bool isDark) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ── Search + Filter chips ──
  Widget _buildSearchFilter(FilterState filterState, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        children: [
          // Search
          TextField(
            controller: _searchController,
            onChanged: (val) =>
                context.read<FilterBloc>().add(UpdateSearch(val)),
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: Icon(Icons.search_rounded,
                  size: 20,
                  color: isDark
                      ? Colors.white38
                      : Colors.black38),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: Icon(Icons.close_rounded,
                    size: 18,
                    color: isDark
                        ? Colors.white38
                        : Colors.black38),
                onPressed: () {
                  _searchController.clear();
                  context
                      .read<FilterBloc>()
                      .add(const UpdateSearch(''));
                },
              )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('All', null, filterState),
                const SizedBox(width: 8),
                _filterChip('To-Do', 'To-Do', filterState),
                const SizedBox(width: 8),
                _filterChip(
                    'In Progress', 'In Progress', filterState),
                const SizedBox(width: 8),
                _filterChip('Done', 'Done', filterState),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
      String label, String? status, FilterState filterState) {
    final isSelected = filterState.statusFilter == status;
    final color = status == 'To-Do'
        ? const Color(0xFF8B5CF6)
        : status == 'In Progress'
        ? const Color(0xFFF59E0B)
        : status == 'Done'
        ? const Color(0xFF10B981)
        : const Color(0xFF6366F1);

    return GestureDetector(
      onTap: () => context
          .read<FilterBloc>()
          .add(UpdateStatusFilter(status)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? color
                : Colors.grey.withOpacity(0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: isSelected
                ? FontWeight.w600
                : FontWeight.w400,
            color: isSelected ? color : Colors.grey,
          ),
        ),
      ),
    );
  }

  // ── Empty state ──
  Widget _buildEmptyState(FilterState filterState, bool isDark) {
    final hasFilter = filterState.statusFilter != null ||
        filterState.searchQuery.isNotEmpty;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasFilter
                  ? Icons.filter_list_off_rounded
                  : Icons.task_alt_rounded,
              size: 48,
              color: const Color(0xFF6366F1).withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            hasFilter ? 'No matching tasks' : 'No tasks yet',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilter
                ? 'Try changing filters'
                : 'Tap + to create your first task',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(TaskModel task) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task?'),
        content: Text(
          'Are you sure you want to delete "${task.title}"?',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context
                  .read<TaskBloc>()
                  .add(DeleteTask(task.id!));
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}