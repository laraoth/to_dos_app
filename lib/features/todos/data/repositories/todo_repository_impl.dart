import 'package:hive/hive.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  final Box<TodoModel> box;

  TodoRepositoryImpl(this.box);

  @override
  Future<void> addTodo(Todo todo) async {
    final model = TodoModel(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      isDone: todo.isDone,
    );
    await box.put(todo.id, model);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await box.delete(id);
  }

  @override
  Future<List<Todo>> getAllTodos() async {
    final values = box.values.toList();
    return values.map((m) => Todo(
      id: m.id,
      title: m.title,
      description: m.description,
      isDone: m.isDone,
    )).toList();
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final existing = box.get(todo.id);
    if (existing != null) {
      final updated = existing.copyWith(
        title: todo.title,
        description: todo.description,
        isDone: todo.isDone,
      );
      await box.put(todo.id, updated);
    }
  }
}
