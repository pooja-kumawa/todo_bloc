import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _repository;

  TaskBloc(this._repository) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<CreateTask>(_onCreateTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await _repository.fetchTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError('Failed to load tasks: $e', []));
    }
  }

  Future<void> _onCreateTask(CreateTask event, Emitter<TaskState> emit) async {
    // Pehle current tasks rakho taki loading ke time bhi dikhayein
    final currentTasks = state is TaskLoaded
        ? (state as TaskLoaded).tasks
        : <TaskModel>[];
    emit(TaskSaving(List.from(currentTasks)));
    try {
      // Server pe asyncio.sleep(2) hai — Flutter ka Dio wait karega
      final newTask = await _repository.createTask(event.task);
      final updatedTasks = await _repository.fetchTasks();
      emit(TaskSaveSuccess(updatedTasks));
    } catch (e) {
      emit(TaskError('Failed to create task: $e', List.from(currentTasks)));
    }
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    final currentTasks = state is TaskLoaded
        ? (state as TaskLoaded).tasks
        : <dynamic>[];
    emit(TaskSaving(List.from(currentTasks)));
    try {
      await _repository.updateTask(event.task);
      final updatedTasks = await _repository.fetchTasks();
      emit(TaskSaveSuccess(updatedTasks));
    } catch (e) {
      emit(TaskError('Failed to update task: $e', List.from(currentTasks)));
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    try {
      await _repository.deleteTask(event.taskId);
      final updatedTasks = await _repository.fetchTasks();
      emit(TaskLoaded(updatedTasks));
    } catch (e) {
      final currentTasks = state is TaskLoaded
          ? (state as TaskLoaded).tasks
          : <dynamic>[];
      emit(TaskError('Failed to delete task: $e', List.from(currentTasks)));
    }
  }
}