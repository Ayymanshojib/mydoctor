import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';

class DoctorService {
  static final _db = FirebaseFirestore.instance;

  /// Seeds doctors into Firestore if none exist
  static Future<void> seedIfEmpty() async {
    final snap = await _db.collection('doctors').limit(1).get();
    if (snap.docs.isEmpty) {
      final batch = _db.batch();
      for (final d in seedDoctors) {
        final ref = _db.collection('doctors').doc();
        batch.set(ref, {...d, 'createdAt': FieldValue.serverTimestamp()});
      }
      await batch.commit();
    }
  }

  /// Real-time stream of all doctors
  static Stream<List<Doctor>> doctorsStream() {
    return _db
        .collection('doctors')
        .orderBy('name')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Doctor.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Add new doctor
  static Future<void> addDoctor(Map<String, dynamic> data) async {
    await _db.collection('doctors').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update existing doctor
  static Future<void> updateDoctor(String id, Map<String, dynamic> data) async {
    await _db.collection('doctors').doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete doctor
  static Future<void> deleteDoctor(String id) async {
    await _db.collection('doctors').doc(id).delete();
  }

  /// Toggle availability
  static Future<void> toggleAvailability(String id, bool current) async {
    await _db.collection('doctors').doc(id).update({
      'isAvailable': !current,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
