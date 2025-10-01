import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/todo.dart';
import '../../../domain/repositories/todo_repository.dart';

part 'todos_state.dart';

class TodosCubit extends Cubit<TodosState> {
  final TodoRepository repository;
  TodosCubit({required this.repository}) : super(TodosInitial());

  Future<void> loadTodos() async {
    emit(TodosLoading());
    try {
      final todos = await repository.getAllTodos();
      emit(TodosLoaded(todos));
    } catch (e) {
      emit(TodosError('Failed to load todos'));
    }
  }

  Future<void> addTodo(String title, {String description = ''}) async {
    final id = const Uuid().v4();
    final todo = Todo(id: id, title: title, description: description);
    await repository.addTodo(todo);
    await loadTodos();
  }

  Future<void> toggleDone(Todo todo) async {
    final updated = Todo(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      isDone: !todo.isDone,
    );
    await repository.updateTodo(updated);
    await loadTodos();
  }

  Future<void> deleteTodo(String id) async {
    await repository.deleteTodo(id);
    await loadTodos();
  }

  Future<void> updateTodo(Todo todo) async {
    await repository.updateTodo(todo);
    await loadTodos();
  }
}
