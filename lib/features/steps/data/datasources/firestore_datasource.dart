
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/step_entity.dart';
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

  String _subcollection(StepType type) {
    return type == StepType.health ? 'health_steps' : 'live_steps';
  }

  @override
  Future<void> backupStep(StepModel model) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) return;

      final uid = user.uid;

      // Ensure user document exists
      await firestore.collection('users').doc(uid).set(
        {
          'uid': uid,
          'email': user.email,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      // Write into the type-specific subcollection
      final subcollection = _subcollection(model.type);
      final doc = await firestore
          .collection('users')
          .doc(uid)
          .collection(subcollection)
          .add(model.toJson());

      debugPrint('[$subcollection] Backed up step with ID: ${doc.id}');
    } catch (e, stack) {
      debugPrint('Error backing up step: $e\n$stack');
    }
  }

  @override
  Future<void> deleteUserSteps() async {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) return;

    // Delete both subcollections
    for (final sub in ['live_steps', 'health_steps']) {
      final snapshot = await firestore
          .collection('users')
          .doc(uid)
          .collection(sub)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
  }
}