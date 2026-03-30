import 'package:equatable/equatable.dart';
import '../../data/models/task_model.dart';

abstract class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

// Saving = 2-second delay wala state (create/update)
class TaskSaving extends TaskState {
  final List<TaskModel> currentTasks;
  const TaskSaving(this.currentTasks);
  @override
  List<Object?> get props => [currentTasks];
}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  const TaskLoaded(this.tasks);
  @override
  List<Object?> get props => [tasks];
}

class TaskError extends TaskState {
  final String message;
  final List<TaskModel> previousTasks;
  const TaskError(this.message, this.previousTasks);
  @override
  List<Object?> get props => [message, previousTasks];
}

class TaskSaveSuccess extends TaskState {
  final List<TaskModel> tasks;
  const TaskSaveSuccess(this.tasks);
  @override
  List<Object?> get props => [tasks];
}