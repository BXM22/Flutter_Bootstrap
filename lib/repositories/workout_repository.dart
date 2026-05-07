import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/workout.dart';
import '../services/firestore_service.dart';

class WorkoutRepository {
  WorkoutRepository(this._service, this._auth);

  final FirestoreService _service;
  final FirebaseAuth _auth;

  String? get _uid => _auth.currentUser?.uid ?? _service.uid;

  Stream<List<Workout>> watchWorkouts() {
    final uid = _uid;
    if (uid == null) {
      return Stream.value(const []);
    }
    return _service.workoutsStream(uid);
  }

  Future<void> saveWorkout(Workout workout) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.upsertWorkout(uid, workout);
  }

  Future<void> deleteWorkout(String workoutId) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.deleteWorkout(uid, workoutId);
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final uid = _uid;
    if (uid == null) return null;
    final snap = await _service.profileDoc(uid).get();
    return snap.data();
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.profileDoc(uid).set(data, SetOptions(merge: true));
  }
}
