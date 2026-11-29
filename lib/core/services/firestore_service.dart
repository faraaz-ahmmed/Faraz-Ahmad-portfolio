
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance =
      FirestoreService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Collection references
  CollectionReference<Map<String, dynamic>> _collection(
    String name,
  ) {
    return _firestore.collection(name);
  }

  // CREATE
  Future<String> addData({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    final docRef = await _collection(collection).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // READ SINGLE DOCUMENT
  Future<Map<String, dynamic>?> getDocument({
    required String collection,
    required String documentId,
  }) async {
    final snapshot = await _collection(collection)
        .doc(documentId)
        .get();

    if (!snapshot.exists) return null;

    return {
      'id': snapshot.id,
      ...snapshot.data()!,
    };
  }

  // READ ALL DOCUMENTS
  Future<List<Map<String, dynamic>>> getAllData({
    required String collection,
  }) async {
    final snapshot = await _collection(collection).get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // REAL-TIME DATA STREAM
  Stream<List<Map<String, dynamic>>> watchCollection({
    required String collection,
  }) {
    return _collection(collection).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            ...doc.data(),
          };
        }).toList();
      },
    );
  }

  // UPDATE
  Future<void> updateData({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    await _collection(collection).doc(documentId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE
  Future<void> deleteData({
    required String collection,
    required String documentId,
  }) async {
    await _collection(collection).doc(documentId).delete();
  }

  // SET OR REPLACE DOCUMENT
  Future<void> setDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    await _collection(collection).doc(documentId).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
