import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';


@HiveType(typeId: 0)
class TodoModel extends HiveObject with EquatableMixin {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final bool isDone;

  TodoModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
  });

  TodoModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isDone,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  List<Object?> get props => [id, title, description, isDone];
}

// ----- Manual TypeAdapter (بدل استخدام build_runner) -----
class TodoModelAdapter extends TypeAdapter<TodoModel> {
  @override
  final int typeId = 0;

  @override
  TodoModel read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final description = reader.readString();
    final isDone = reader.readBool();
    return TodoModel(id: id, title: title, description: description, isDone: isDone);
  }

  @override
  void write(BinaryWriter writer, TodoModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeBool(obj.isDone);
  }
}
