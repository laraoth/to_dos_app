import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:todo/core/app_colors.dart';
import 'package:todo/core/app_text_styles.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/todo_model.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../cubit/cubit/todos_cubit.dart';

enum TodoFilter { all, completed, pending }

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<TodoModel>('todos_box');
    final repo = TodoRepositoryImpl(box);

    return BlocProvider(
      create: (_) => TodosCubit(repository: repo)..loadTodos(),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  TodoFilter _currentFilter = TodoFilter.all;
  String _searchQuery = '';

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  void _showAddDialog(BuildContext ctx, {Todo? todo}) {
    if (todo != null) {
      _titleCtrl.text = todo.title;
      _descCtrl.text = todo.description ?? '';
    } else {
      _titleCtrl.clear();
      _descCtrl.clear();
    }

    showDialog(
      context: ctx,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(todo != null ? 'Edit Task' : 'Add New Task', style: AppTextStyles.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppColors.danger)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final title = _titleCtrl.text.trim();
                final desc = _descCtrl.text.trim();
                if (title.isNotEmpty) {
                  if (todo != null) {
                    final updated = Todo(
                      id: todo.id,
                      title: title,
                      description: desc,
                      isDone: todo.isDone,
                    );
                    context.read<TodosCubit>().updateTodo(updated);
                  } else {
                    context.read<TodosCubit>().addTodo(title, description: desc);
                  }
                  Navigator.pop(ctx);
                }
              },
              child: Text(todo != null ? 'Update' : 'Add'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('My Tasks', style: AppTextStyles.title),
        backgroundColor: Colors.lightBlueAccent,
        elevation: 4,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.toLowerCase();
                  });
                },
              ),
            ),
            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _currentFilter == TodoFilter.all,
                    onSelected: (_) => setState(() => _currentFilter = TodoFilter.all),
                  ),
                  ChoiceChip(
                    label: const Text('Completed'),
                    selected: _currentFilter == TodoFilter.completed,
                    onSelected: (_) => setState(() => _currentFilter = TodoFilter.completed),
                  ),
                  ChoiceChip(
                    label: const Text('Pending'),
                    selected: _currentFilter == TodoFilter.pending,
                    onSelected: (_) => setState(() => _currentFilter = TodoFilter.pending),
                  ),
                ],
              ),
            ),
            // Task list
            Expanded(
              child: BlocBuilder<TodosCubit, TodosState>(
                builder: (context, state) {
                  if (state is TodosLoading) {
                    return const Center(
                        child: CircularProgressIndicator(color: Colors.lightBlueAccent));
                  } else if (state is TodosLoaded) {
                    // Apply search & filter
                    final filteredTodos = state.todos.where((todo) {
                      final matchesSearch = todo.title.toLowerCase().contains(_searchQuery);
                      switch (_currentFilter) {
                        case TodoFilter.completed:
                          return todo.isDone && matchesSearch;
                        case TodoFilter.pending:
                          return !todo.isDone && matchesSearch;
                        case TodoFilter.all:
                        default:
                          return matchesSearch;
                      }
                    }).toList();

                    if (filteredTodos.isEmpty) {
                      return const Center(
                        child: Text(
                          'No tasks match your search/filter.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.subtitle,
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredTodos.length,
                      itemBuilder: (ctx, i) {
                        final todo = filteredTodos[i];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            title: Text(
                              todo.title,
                              style: AppTextStyles.title.copyWith(
                                decoration: todo.isDone ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            subtitle: todo.description != null && todo.description!.isNotEmpty
                                ? Text(todo.description!, style: AppTextStyles.subtitle)
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.check_circle,
                                      color: todo.isDone ? AppColors.success : Colors.grey),
                                  onPressed: () => context.read<TodosCubit>().toggleDone(todo),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: AppColors.danger),
                                  onPressed: () => context.read<TodosCubit>().deleteTodo(todo.id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.grey),
                                  onPressed: () => _showAddDialog(context, todo: todo),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  } else if (state is TodosError) {
                    return Center(
                      child: Text(
                        state.message,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.lightBlueAccent,
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
