import '../entities/task.dart';
import '../repositories/task_repository.dart';

class CreateTask {
  final TaskRepository repository;
  CreateTask(this.repository);

  Future<void> execute(Task task) {
    return repository.createTask(task);
  }
}
