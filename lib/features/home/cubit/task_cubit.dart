import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/constants/utils.dart';
import 'package:frontend/features/home/repository/task_local_repository.dart';
import 'package:frontend/features/home/repository/task_remote_repository.dart';
import 'package:frontend/models/task_model.dart';

part 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit() : super(TaskInitial());
  final taskRemoteRepository = TaskRemoteRepository();
  final taskLocalRepository = TaskLocalRepository();

  Future<void> createNewTask({
    required String title,
    required String uid,
    required String description,
    required Color color,
    required String token,
    required DateTime dueAt,
  }) async {
    try {
      emit(TaskLoading());
      final taskModel = await taskRemoteRepository.createTask(
        uid: uid,
        title: title,
        description: description,
        hexColor: rgbToHex(color),
        token: token,
        dueAt: dueAt,
      );
      await taskLocalRepository.insertTask(taskModel);

      emit(TaskActionSuccess());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> getAllTasks({required String token}) async {
    try {
      emit(TaskLoading());
      final tasks = await taskRemoteRepository.getTasks(token: token);
      emit(TaskLoaded(tasks));
    } catch (e) {
      print("error $e");
      emit(TaskError(e.toString()));
    }
  }

  Future<void> syncTasks(String token) async {
    try {
      final unsyncedTasks = await taskLocalRepository.getUnsyncedTasks();
      if (unsyncedTasks.isNotEmpty) {
        final isSynced = await taskRemoteRepository.sync(
          token: token,
          tasks: unsyncedTasks,
        );
        print("is sync $isSynced");
        if (isSynced) {
          print("synced done");
          for (final task in unsyncedTasks) {
            await taskLocalRepository.updateRowValue(task.id, 1);
          }
        }
      }
    } catch (e) {
      print("error $e");
    }
  }
}
