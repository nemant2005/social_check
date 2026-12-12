import 'package:cloud_firestore/cloud_firestore.dart';

/// Thin wrapper over Firestore. Controllers use this; views never do.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _db.collection(path);
}