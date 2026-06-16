import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/step_model.dart';

abstract class FirestoreDataSource {
  Future<void> backupStep(StepModel model);

  Future<void> deleteUserSteps();
}

class FirestoreDataSourceImpl implements FirestoreDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  FirestoreDataSourceImpl({
    required this.firestore,
    required this.firebaseAuth,
  });

  @override
  Future<void> deleteUserSteps() async {
    final uid = firebaseAuth.currentUser?.uid;

    if (uid == null) return;

    final snapshot = await firestore
        .collection('users')
        .doc(uid)
        .collection('steps')
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

 @override
Future<void> backupStep(
  StepModel model,
) async {
  try {
    final user = firebaseAuth.currentUser;

    if (user == null) {
      return;
    }

    final uid = user.uid;

    // Create user document first
    await firestore
        .collection('users')
        .doc(uid)
        .set(
      {
        'uid': uid,
        'email': user.email,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(
        merge: true,
      ),
    );

    // Add step record
    final doc = await firestore
        .collection('users')
        .doc(uid)
        .collection('steps')
        .add(
          model.toJson(),
        );

debugPrint(
      'Step record backed up with ID: ${doc.id}',
    );

    final snapshot = await firestore
        .collection('users')
        .doc(uid)
        .collection('steps')
        .get();

debugPrint(
      'Total step records for user $uid: ${snapshot.docs.length}',
    );
  } catch (e, stackTrace) {
   debugPrint(
      'Error backing up step: $e\n$stackTrace',
    );  
  }
}
}
