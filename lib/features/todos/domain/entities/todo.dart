import 'package:equatable/equatable.dart';

class Todo extends Equatable {
  final String id;
  final String title;
  final String description;
  final bool isDone;

  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
  });

  @override
  List<Object?> get props => [id, title, description, isDone];
}
