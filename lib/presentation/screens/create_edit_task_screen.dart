import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_event.dart';
import '../../bloc/task/task_state.dart';
import '../../bloc/draft/draft_bloc.dart';
import '../../bloc/draft/draft_event.dart';
import '../../bloc/draft/draft_state.dart';
import '../../core/constants.dart';
import '../../data/models/task_model.dart';
import '../widgets/loading_button.dart';

class CreateEditTaskScreen extends StatefulWidget {
  final TaskModel? existingTask;

  const CreateEditTaskScreen({super.key, this.existingTask});

  @override
  State<CreateEditTaskScreen> createState() => _CreateEditTaskScreenState();
}

class _CreateEditTaskScreenState extends State<CreateEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  String _selectedStatus = 'To-Do';
  DateTime? _selectedDate;
  int? _selectedBlockedById;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.existingTask != null;

    if (_isEditMode) {
      // Edit mode: existing task se fill karo
      final t = widget.existingTask!;
      _titleController = TextEditingController(text: t.title);
      _descController = TextEditingController(text: t.description);
      _selectedStatus = t.status;
      _selectedBlockedById = t.blockedById;
      try {
        _selectedDate = DateTime.parse(t.dueDate);
      } catch (_) {}
    } else {
      // Create mode: pehle draft load karo
      _titleController = TextEditingController();
      _descController = TextEditingController();
      context.read<DraftBloc>().add(LoadDraft());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveDraft() {
    if (!_isEditMode) {
      context.read<DraftBloc>().add(UpdateDraft(
        title: _titleController.text,
        description: _descController.text,
      ));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveTask(List<TaskModel> allTasks) {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date')),
      );
      return;
    }

    final task = TaskModel(
      id: _isEditMode ? widget.existingTask!.id : null,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      dueDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
      status: _selectedStatus,
      blockedById: _selectedBlockedById,
    );

    if (_isEditMode) {
      context.read<TaskBloc>().add(UpdateTask(task));
    } else {
      // Draft clear karo after save
      context.read<DraftBloc>().add(ClearDraft());
      context.read<TaskBloc>().add(CreateTask(task));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskSaveSuccess) {
          Navigator.of(context).pop();
        }
        if (state is TaskError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditMode ? 'Edit Task' : 'New Task'),
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            final isSaving = taskState is TaskSaving;

            // Draft se prefill (only for create mode)
            if (!_isEditMode) {
              return BlocBuilder<DraftBloc, DraftState>(
                builder: (context, draftState) {
                  // Draft load hone ke baad fill karo (only once)
                  if (_titleController.text.isEmpty &&
                      draftState.title.isNotEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _titleController.text = draftState.title;
                      _descController.text = draftState.description;
                    });
                  }
                  return _buildForm(context, taskState, isSaving);
                },
              );
            }
            return _buildForm(context, taskState, isSaving);
          },
        ),
      ),
    );
  }

  Widget _buildForm(
      BuildContext context, TaskState taskState, bool isSaving) {
    // Get all tasks for blocked_by dropdown
    List<TaskModel> allTasks = [];
    if (taskState is TaskLoaded) allTasks = taskState.tasks;
    if (taskState is TaskSaving) allTasks = taskState.currentTasks;
    if (taskState is TaskSaveSuccess) allTasks = taskState.tasks;

    // Remove self from dropdown
    final otherTasks = allTasks
        .where((t) => t.id != widget.existingTask?.id)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Title ---
            _label('Title'),
            TextFormField(
              controller: _titleController,
              onChanged: (_) => _saveDraft(),
              decoration: const InputDecoration(hintText: 'Task title'),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'Title required' : null,
            ),
            const SizedBox(height: 16),

            // --- Description ---
            _label('Description'),
            TextFormField(
              controller: _descController,
              onChanged: (_) => _saveDraft(),
              decoration:
              const InputDecoration(hintText: 'Optional description'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // --- Due Date ---
            _label('Due Date'),
            InkWell(
              onTap: _pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      _selectedDate == null
                          ? 'Select date'
                          : DateFormat('dd MMM yyyy').format(_selectedDate!),
                      style: TextStyle(
                        color: _selectedDate == null
                            ? Colors.grey.shade400
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Status ---
            _label('Status'),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(),
              items: AppConstants.statusOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: isSaving
                  ? null
                  : (val) {
                if (val != null)
                  setState(() => _selectedStatus = val);
              },
            ),
            const SizedBox(height: 16),

            // --- Blocked By ---
            _label('Blocked By (Optional)'),
            DropdownButtonFormField<int?>(
              value: otherTasks.any((t) => t.id == _selectedBlockedById)
                  ? _selectedBlockedById
                  : null,
              decoration:
              const InputDecoration(hintText: 'None'),
              items: [
                const DropdownMenuItem<int?>(
                    value: null, child: Text('None')),
                ...otherTasks.map((t) => DropdownMenuItem<int?>(
                  value: t.id,
                  child: Text(t.title,
                      overflow: TextOverflow.ellipsis),
                )),
              ],
              onChanged: isSaving
                  ? null
                  : (val) => setState(() => _selectedBlockedById = val),
            ),
            const SizedBox(height: 32),

            // --- Save Button ---
            // LoadingButton: isSaving=true pe spinner + disabled
            LoadingButton(
              label: _isEditMode ? 'Update Task' : 'Create Task',
              isSaving: isSaving,
              onPressed: isSaving
                  ? null
                  : () => _saveTask(
                  taskState is TaskLoaded
                      ? taskState.tasks
                      : <TaskModel>[]),
            ),

            // Saving indicator message
            if (isSaving) ...[
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Saving task, please wait...',
                  style:
                  TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151)),
      ),
    );
  }
}