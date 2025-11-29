// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class TaskModel {
  final String id;
  final String uid;
  final String title;
  final String description;
  final String hexColor;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime dueAt;
  final int isSynced;
  TaskModel({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.hexColor,
    required this.createdAt,
    required this.updatedAt,
    required this.dueAt,
    required this.isSynced,
  });

  TaskModel copyWith({
    String? id,
    String? uid,
    String? title,
    String? description,
    String? hexColor,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueAt,
    int? isSynced,
  }) {
    return TaskModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      title: title ?? this.title,
      description: description ?? this.description,
      hexColor: hexColor ?? this.hexColor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueAt: dueAt ?? this.dueAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'title': title,
      'description': description,
      'hexColor': hexColor,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'dueAt': dueAt.toIso8601String(),
      "isSynced": isSynced,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] ?? "",
      uid: map['uid'] ?? "",
      title: map['title'] ?? "",
      description: map['description'] ?? "",
      hexColor: map['hexColor'] ?? "",
      createdAt: parseDate(
        map['createdAt'] != null ? map['createdAt'].toString() : "",
      ),
      updatedAt: parseDate(
        map['updatedAt'] != null ? map['updatedAt'].toString() : "",
      ),
      dueAt: parseDate(map['dueAt'] != null ? map['dueAt'].toString() : ""),
      isSynced: map['isSynced'] ?? 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory TaskModel.fromJson(String source) =>
      TaskModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'TaskModel(id: $id, uid: $uid, title: $title, description: $description, hexColor : $hexColor, createdAt: $createdAt, updatedAt: $updatedAt, dueAt: $dueAt)';
  }

  @override
  bool operator ==(covariant TaskModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.uid == uid &&
        other.title == title &&
        other.description == description &&
        other.hexColor == hexColor &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.dueAt == dueAt &&
        other.isSynced == isSynced;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        uid.hashCode ^
        title.hashCode ^
        description.hashCode ^
        hexColor.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        dueAt.hashCode ^
        isSynced.hashCode;
  }

  static DateTime parseDate(dynamic value) {
    if (value == null) {
      return DateTime.now();
    }

    // If value is int (timestamp in millis)
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    // If value is string but contains only digits → treat as millis
    if (value is String && RegExp(r'^\d+$').hasMatch(value)) {
      return DateTime.fromMillisecondsSinceEpoch(int.parse(value));
    }

    // Else, treat it as ISO string
    return DateTime.parse(value.toString());
  }
}
