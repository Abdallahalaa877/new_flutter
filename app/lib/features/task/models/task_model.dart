class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String dueDate;
  final String priority;
  final String status;
  final bool isFavorite;
  final String? createdAt;
  final String? updatedAt;

  TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.dueDate,
    required this.priority,
    required this.status,
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      dueDate: json['due_date'] ?? '',
      priority: json['priority'] ?? 'Low',
      status: json['status'] ?? 'pending',
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'due_date': dueDate,
      'priority': priority,
      'status': status,
      'is_favorite': isFavorite,
    };
  }

  TaskModel copyWith({
    String? title,
    String? description,
    String? dueDate,
    String? priority,
    String? status,
    bool? isFavorite,
  }) {
    return TaskModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
