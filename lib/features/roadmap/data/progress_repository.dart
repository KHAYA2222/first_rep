import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'roadmap_schedule.dart';

class ProgressRepository {
  ProgressRepository()
    : _user = FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUserId());

  final DocumentReference<Map<String, dynamic>> _user;

  Stream<RoadmapSchedule> watchSchedule() {
    return _user
        .collection('settings')
        .doc('roadmap')
        .snapshots()
        .map(
          (snapshot) => snapshot.exists
              ? RoadmapSchedule.fromData(snapshot.data()!)
              : RoadmapSchedule.initial(),
        );
  }

  Future<void> saveSchedule(RoadmapSchedule schedule) {
    final revision = _user.collection('completed_workouts').doc().id;
    return _user
        .collection('settings')
        .doc('roadmap')
        .set(schedule.toData(revision));
  }

  Stream<Set<String>> watchCompleted(String? revision) {
    final prefix = revision == null ? '' : '${revision}_';
    final collection = _user.collection('completed_workouts');
    final query = revision == null
        ? collection
        : collection.orderBy(FieldPath.documentId).startAt([prefix]).endAt([
            '$prefix\uf8ff',
          ]);
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => doc.id)
          .where(
            (id) =>
                revision == null ? !id.contains('_') : id.startsWith(prefix),
          )
          .map((id) => id.substring(prefix.length))
          .toSet(),
    );
  }

  Future<void> setCompleted(String id, bool completed, String? revision) {
    final workout = _user
        .collection('completed_workouts')
        .doc(revision == null ? id : '${revision}_$id');
    if (completed) {
      return workout.set({'completed': true});
    }
    return workout.delete();
  }

  static String _currentUserId() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('ProgressRepository requires an authenticated user.');
    }
    return userId;
  }
}
