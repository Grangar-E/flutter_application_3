import 'storage.dart';

import 'todo.dart';

class TodoRepository {
  final Map<int, Todo> _data = {};

  TodoRepository() {
    try {
      final data = Storage.read();
      if (data == null) return;

      for (final row in data['items']) {
        final item = Todo.fromJson(row);
        _data[item.id] = item;
      }
    } catch (e) {
      Storage.error = 'Не удалось прочитать сохранённые записи';
    }
  }

  void persist() {
    Storage.write({
      'items': [for (final item in _data.values) item.toJson()],
    });
  }

  void save(Todo item) {
    _data[item.id] = item;
    persist();
  }

  void remove(Todo item) {
    _data.remove(item.id);
    persist();
  }

  int get count {
    return _data.length;
  }

  int get done {
    int result = 0;
    for (final task in _data.values) {
      if (task.done) {
        result++;
      }
    }
    return result;
  }

  List<Todo> find(String query, int filter) {
    List<Todo> result = [];
    String search = query.trim().toLowerCase();
    for (final task in _data.values) {
      if (filter == 1 && task.done) {
        continue;
      }
      if (filter == 2 && !task.done) {
        continue;
      }
      if (task.title.toLowerCase().contains(search)) {
        result.add(task);
      }
    }
    return result;
  }
}
