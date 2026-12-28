import 'todo.dart';
import 'todo_repository.dart';

class TodoLogic {
  final repository = TodoRepository();
  String query = '';
  int filter = 0;
  final filters = ['Все', 'Активные', 'Выполненные'];

  List<Todo> getTasks() {
    return repository.find(query, filter);
  }

  void toggle(Todo task) {
    task.done = !task.done;
    repository.save(task);
  }

  void save(Todo task, {bool reset = false}) {
    repository.save(task);
    if (reset) {
      query = '';
      filter = 0;
    }
  }
}
