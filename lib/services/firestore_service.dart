import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/personal_data.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final User? _user = FirebaseAuth.instance.currentUser;

  CollectionReference get _userCollection =>
      _db.collection('app_data').doc(_user!.uid).collection('personal_records');

  Future<void> addPersonalData(PersonalData data) async {
    await _userCollection.add(data.toMap());
  }

  Future<void> updatePersonalData(String id, PersonalData data) async {
    await _userCollection.doc(id).update(data.toMap());
  }

  Future<void> deletePersonalData(String id) async {
    await _userCollection.doc(id).delete();
  }

  Stream<List<PersonalData>> getPersonalData() {
    return _userCollection.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => PersonalData.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }
}