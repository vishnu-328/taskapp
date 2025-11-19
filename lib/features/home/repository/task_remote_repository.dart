import 'dart:convert';
import 'package:frontend/core/constants/constants.dart';
import 'package:frontend/models/task_model.dart';
import 'package:frontend/services/sp_service.dart';
import 'package:http/http.dart' as http;

class TaskRemoteRepository {
  final spService = SpService();

  Future<TaskModel> createTask({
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
      rethrow;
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

      return tasks;
    } catch (e) {
      print('error $e');
      rethrow;
    }
  }
}
