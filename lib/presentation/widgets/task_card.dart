import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
  });

  Color get _statusColor {
    switch (task.status) {
      case 'Done':
        return const Color(0xFF10B981);
      case 'In Progress':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF8B5CF6);
    }
  }

  IconData get _statusIcon {
    switch (task.status) {
      case 'Done':
        return Icons.check_circle_rounded;
      case 'In Progress':
        return Icons.timelapse_rounded;
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBlocked = task.isBlocked;
    final isDone = task.status == 'Done';

    return Opacity(
      opacity: isBlocked ? 0.45 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C28) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isBlocked
                ? Colors.orange.withOpacity(0.3)
                : isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.black.withOpacity(0.06),
          ),
          // Left accent bar using status color
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Left color accent bar
                Container(
                  width: 4,
                  color: isBlocked
                      ? Colors.orange
                      : _statusColor,
                ),
                // Card content
                Expanded(
                  child: InkWell(
                    onTap: isBlocked ? null : onTap,
                    borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              // Status icon
                              Icon(
                                _statusIcon,
                                size: 20,
                                color: _statusColor,
                              ),
                              const SizedBox(width: 10),
                              // Title
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: isBlocked
                                        ? Colors.grey
                                        : isDark
                                        ? Colors.white
                                        : const Color(0xFF0F0F14),
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: Colors.grey,
                                  ),
                                ),
                              ),
                              // Delete button
                              GestureDetector(
                                onTap: onDelete,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: Colors.red.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding:
                              const EdgeInsets.only(left: 30),
                              child: Text(
                                task.description,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black45,
                                  height: 1.4,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          // Bottom row
                          Padding(
                            padding: const EdgeInsets.only(left: 30),
                            child: Row(
                              children: [
                                // Due date
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 12,
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  task.dueDate,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black45,
                                  ),
                                ),
                                const Spacer(),
                                // Status badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _statusColor
                                        .withOpacity(0.12),
                                    borderRadius:
                                    BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    task.status,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _statusColor,
                                    ),
                                  ),
                                ),
                                // Blocked indicator
                                if (isBlocked) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange
                                          .withOpacity(0.12),
                                      borderRadius:
                                      BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.lock_rounded,
                                            size: 10,
                                            color: Colors.orange
                                                .shade600),
                                        const SizedBox(width: 3),
                                        Text(
                                          'Blocked',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            fontWeight:
                                            FontWeight.w600,
                                            color: Colors
                                                .orange.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}