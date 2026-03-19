import '../../../core/api_client.dart';
import '../models/task_model.dart';

class TaskRepository {
  final ApiClient _apiClient;

  TaskRepository(this._apiClient);

  Future<List<TaskModel>> getTasks({int page = 1, int limit = 10}) async {
    final response = await _apiClient.dio.get('/tasks', queryParameters: {
      'page': page,
      'limit': limit,
    });
    
    final data = response.data['data'] as List;
    return data.map((e) => TaskModel.fromJson(e)).toList();
  }

  Future<TaskModel> createTask(String title, String? description) async {
    final response = await _apiClient.dio.post('/tasks', data: {
      'title': title,
      'description': description,
    });
    return TaskModel.fromJson(response.data);
  }

  Future<TaskModel> updateTask(String id, String title, String? description) async {
    final response = await _apiClient.dio.patch('/tasks/$id', data: {
      'title': title,
      'description': description,
    });
    return TaskModel.fromJson(response.data);
  }

  Future<TaskModel> toggleTask(String id) async {
    final response = await _apiClient.dio.patch('/tasks/$id/toggle');
    return TaskModel.fromJson(response.data);
  }

  Future<void> deleteTask(String id) async {
    await _apiClient.dio.delete('/tasks/$id');
  }
}
