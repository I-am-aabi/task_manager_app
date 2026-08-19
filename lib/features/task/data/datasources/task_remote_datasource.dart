import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/task_model.dart';

class TaskRemoteDataSource {
  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  Future<List<TaskModel>> getTasks() async {
    final firestore = _firestore;
    if (firestore == null) return [];
    try {
      final snapshot = await firestore.collection(AppConstants.firestoreCollection).get();
      return snapshot.docs.map((doc) => TaskModel.fromFirestoreDoc(doc)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveTask(TaskModel task) async {
    final firestore = _firestore;
    if (firestore == null) return false;
    try {
      await firestore
          .collection(AppConstants.firestoreCollection)
          .doc(task.id)
          .set(task.toFirestoreJson(), SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteTask(String id) async {
    final firestore = _firestore;
    if (firestore == null) return false;
    try {
      await firestore.collection(AppConstants.firestoreCollection).doc(id).delete();
      return true;
    } catch (_) {
      return false;
    }
  }
}
