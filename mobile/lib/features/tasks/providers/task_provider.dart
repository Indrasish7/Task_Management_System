import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../repositories/task_repository.dart';
import '../models/task_model.dart';

final taskRepositoryProvider = Provider((ref) {
  return TaskRepository(ref.watch(apiClientProvider));
});

final taskListProvider = StateNotifierProvider<TaskListNotifier, AsyncValue<List<TaskModel>>>((ref) {
  return TaskListNotifier(ref.watch(taskRepositoryProvider));
});

class TaskListNotifier extends StateNotifier<AsyncValue<List<TaskModel>>> {
  final TaskRepository _repository;
  int _currentPage = 1;
  bool _hasMore = true;

  TaskListNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchTasks();
  }

  Future<void> fetchTasks({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    if (!_hasMore && !refresh) return;

    try {
      if (refresh) state = const AsyncValue.loading();
      
      final tasks = await _repository.getTasks(page: _currentPage, limit: 15);
      
      if (tasks.isEmpty) {
        _hasMore = false;
      }

      if (refresh || state.value == null) {
        state = AsyncValue.data(tasks);
      } else {
        state = AsyncValue.data([...state.value!, ...tasks]);
      }
      _currentPage++;
    } catch (e, st) {
      if (refresh) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> toggleTask(String id) async {
    try {
      final updatedTask = await _repository.toggleTask(id);
      
      if (state.value != null) {
        state = AsyncValue.data(state.value!.map((t) {
          return t.id == id ? updatedTask : t;
        }).toList());
      }
    } catch (e) {
      // gracefully fail
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      if (state.value != null) {
        state = AsyncValue.data(state.value!.where((t) => t.id != id).toList());
      }
    } catch (e) { }
  }

  Future<void> addTask(String title, String? description) async {
    try {
      final newTask = await _repository.createTask(title, description);
      if (state.value != null) {
        state = AsyncValue.data([newTask, ...state.value!]);
      }
    } catch (e) { }
  }

  Future<void> updateTask(String id, String title, String? description) async {
    try {
      final updatedTask = await _repository.updateTask(id, title, description);
      if (state.value != null) {
        state = AsyncValue.data(state.value!.map((t) {
          return t.id == id ? updatedTask : t;
        }).toList());
      }
    } catch (e) { }
  }
}
