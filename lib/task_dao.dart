import 'package:floor/floor.dart';
import 'task_entity.dart';

@dao
abstract class TaskDao {
  @Query('SELECT * FROM Task')
  Stream<List<Task>> findAll(); // ubah Future jadi Stream

  @insert
  Future<void> insertTask(Task task);

  @update
  Future<void> updateTask(Task task);

  @delete
  Future<void> deleteTask(Task task);
}
