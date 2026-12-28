class Todo {
  final int id;
  final String title;

  final DateTime created;
  bool done;
  Todo(this.id, this.title, this.created, this.done);
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created': created.toIso8601String(),
      'done': done,
    };
  }

  factory Todo.fromJson(Map<String, dynamic> data) {
    return Todo(
      data['id'],
      data['title'],
      DateTime.parse(data['created']),
      data['done'],
    );
  }
}
