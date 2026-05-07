import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/workout.dart';

class FirestoreService {
  FirestoreService(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String? get uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> workoutsCol(String userId) {
    return _db.collection('users').doc(userId).collection('workouts');
  }

  DocumentReference<Map<String, dynamic>> profileDoc(String userId) {
    return _db.collection('users').doc(userId).collection('profile').doc('settings');
  }

  Stream<List<Workout>> workoutsStream(String userId) {
    return workoutsCol(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) => parseWorkoutDoc(d.id, d.data())).toList();
    });
  }

  Future<void> upsertWorkout(String userId, Workout workout) async {
    await workoutsCol(userId).doc(workout.id).set(workoutToFirestore(workout));
  }

  Future<void> deleteWorkout(String userId, String workoutId) async {
    await workoutsCol(userId).doc(workoutId).delete();
  }

  static Map<String, dynamic> workoutToFirestore(Workout w) {
    final map = w.toMap();
    map['date'] = Timestamp.fromDate(w.date);
    if (w.completedAt != null) {
      map['completedAt'] = Timestamp.fromDate(w.completedAt!);
    } else {
      map.remove('completedAt');
    }
    map.remove('id');
    return map;
  }

  static Workout parseWorkoutDoc(String id, Map<String, dynamic> data) {
    final date = _readDate(data['date']) ?? DateTime.now();
    final completedAt = data['completedAt'] != null
        ? _readDate(data['completedAt'])
        : null;
    final base = Workout.fromMap(id, {
      ...data,
      'date': date.toIso8601String(),
      if (completedAt != null) 'completedAt': completedAt.toIso8601String(),
    });
    return base;
  }

  static DateTime? _readDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}
