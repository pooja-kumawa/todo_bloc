import 'package:dio/dio.dart';
import '../models/task_model.dart';
import '../../core/constants.dart';

class TaskRepository {
  final Dio _dio;

  TaskRepository()
      : _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30), // 2s delay server side
  ));

  Future<List<TaskModel>> fetchTasks() async {
    final response = await _dio.get('/tasks');
    return (response.data as List)
        .map((json) => TaskModel.fromJson(json))
        .toList();
  }

  Future<TaskModel> createTask(TaskModel task) async {
    final response = await _dio.post('/tasks', data: task.toJson());
    return TaskModel.fromJson(response.data);
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    final response =
    await _dio.put('/tasks/${task.id}', data: task.toJson());
    return TaskModel.fromJson(response.data);
  }

  Future<void> deleteTask(int taskId) async {
    await _dio.delete('/tasks/$taskId');
  }
}