// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:frontend/models/task_model.dart';

sealed class AddTaskState {}

class AddTaskLoading extends AddTaskState {}

class AddTaskInitial extends AddTaskState {}

class AddTaskSuccess extends AddTaskState {
  final TaskModel taskModel;
  AddTaskSuccess(this.taskModel);
}

class AddTaskError extends AddTaskState {
  final String error;

  AddTaskError(this.error);
}
