import 'storage.dart';

import 'package:flutter/material.dart';

import 'todo.dart';

import 'state.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});
  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TodoLogic logic = TodoLogic();
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> edit([Todo? old]) async {
    final result = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (_) => TaskForm(old, DateTime.now())),
    );
    if (result != null && mounted) {
      if (old == null) search.clear();
      setState(() {
        logic.save(result, reset: old == null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = logic.getTasks();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 100),
              children: [
                if (Storage.error != null)
                  Text(
                    Storage.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                Text(
                  'Список задач',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Поиск по названию',
                  ),
                  onChanged: (text) {
                    setState(() {
                      logic.query = text;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: [
                    for (int i = 0; i < logic.filters.length; i++)
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(logic.filters[i]),
                        selected: i == logic.filter,
                        onSelected: (_) {
                          setState(() {
                            logic.filter = i;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Выполнено: ${logic.repository.done} из ${logic.repository.count}',
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: logic.repository.count == 0
                      ? 0
                      : logic.repository.done / logic.repository.count,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(Icons.task_alt, size: 42, color: scheme.primary),
                        const SizedBox(height: 10),
                        Text(
                          logic.repository.count == 0
                              ? 'Добавьте первую задачу'
                              : 'Нет подходящих задач',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                for (final item in items)
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      onTap: () => edit(item),
                      leading: Checkbox(
                        value: item.done,
                        onChanged: (_) {
                          setState(() {
                            logic.toggle(item);
                          });
                        },
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          decoration: item.done
                              ? TextDecoration.lineThrough
                              : null,
                          color: item.done ? Colors.grey : null,
                        ),
                      ),
                      subtitle: Text(
                        'Создана: ${MaterialLocalizations.of(context).formatCompactDate(item.created)}',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Удалить',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          setState(() {
                            logic.repository.remove(item);
                          });
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.clearSnackBars();
                          messenger.showSnackBar(
                            SnackBar(
                              content: const Text('Запись удалена'),
                              action: SnackBarAction(
                                label: 'Вернуть',
                                onPressed: () {
                                  if (mounted) {
                                    setState(() {
                                      logic.save(item);
                                    });
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TaskForm extends StatefulWidget {
  final Todo? old;
  final DateTime date;
  const TaskForm(this.old, this.date, {super.key});
  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final form = GlobalKey<FormState>();
  late String title = widget.old?.title ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.old == null ? 'Новая задача' : 'Редактирование'),
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                initialValue: title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Название'),
                onChanged: (v) => title = v,
                validator: (text) {
                  if (text == null || text.trim().isEmpty) {
                    return 'Введите название';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 26),
              FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;

                  Navigator.pop(
                    context,
                    Todo(
                      widget.old?.id ?? DateTime.now().microsecondsSinceEpoch,
                      title.trim(),
                      widget.old?.created ?? widget.date,
                      widget.old?.done ?? false,
                    ),
                  );
                },
                child: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
