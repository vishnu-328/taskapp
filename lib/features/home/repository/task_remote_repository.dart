import 'dart:convert';
import 'package:frontend/core/constants/constants.dart';
import 'package:frontend/features/home/repository/task_local_repository.dart';
import 'package:frontend/models/task_model.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class TaskRemoteRepository {
  final TaskLocalRepository taskLocalRepository = TaskLocalRepository();

  Future<TaskModel> createTask({
    required String uid,
    required String title,
    required String description,
    required String hexColor,
    required String token,
    required DateTime dueAt,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('${Constants.backendUri}/task'),
        headers: {"Content-Type": "application/json", "x-auth-token": token},
        body: jsonEncode({
          "title": title,
          "description": description,
          "hexColor": hexColor,
          "dueAt": dueAt.toIso8601String(),
        }),
      );

      if (res.statusCode != 201) {
        throw jsonDecode(res.body)['error'];
      }

      return TaskModel.fromJson(res.body);
    } catch (e) {
      try {
        final taskModel = TaskModel(
          id: Uuid().v4(),
          uid: uid,
          title: title,
          description: description,
          hexColor: hexColor,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          dueAt: dueAt,
          isSynced: 0,
        );
        await taskLocalRepository.insertTask(taskModel);
        return taskModel;
      } catch (e) {
        rethrow;
      }
    }
  }

  Future<List<TaskModel>> getTasks({required String token}) async {
    try {
      final res = await http.get(
        Uri.parse('${Constants.backendUri}/task'),
        headers: {"Content-Type": "application/json", "x-auth-token": token},
      );

      print(res.body);

      if (res.statusCode != 200) {
        throw jsonDecode(res.body)['error'];
      }

      final List<dynamic> data = jsonDecode(res.body);
      List<TaskModel> tasks = [];

      for (int i = 0; i < data.length; i++) {
        tasks.add(TaskModel.fromMap(data[i]));
      }
      await taskLocalRepository.insertTasks(tasks);

      return tasks;
    } catch (e) {
      final tasks = await taskLocalRepository.getTasks();

      if (tasks.isNotEmpty) {
        return tasks;
      }

      rethrow;
    }
  }

  Future<bool> sync({
    required String token,
    required List<TaskModel> tasks,
  }) async {
    try {
      final taskList = [];
      for (var task in tasks) {
        taskList.add(task.toMap());
      }

      print("syc data called");
      final res = await http.post(
        Uri.parse('${Constants.backendUri}/task/sync'),
        headers: {"Content-Type": "application/json", "x-auth-token": token},

        body: jsonEncode(taskList),
      );

      print(res.body);
      print("respomse ${res.statusCode}");

      if (res.statusCode != 201) {
        throw jsonDecode(res.body)['error'];
      }

      return true;
    } catch (e) {
      print("remote $e");
      return false;
    }
  }
}
