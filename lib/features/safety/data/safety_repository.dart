import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final safetyRepositoryProvider = Provider<SafetyRepository>((ref) {
  return SafetyRepository(firestore: FirebaseFirestore.instance);
});

class SafetyRepository {
  final FirebaseFirestore firestore;

  SafetyRepository({required this.firestore});

  Future<void> blockUser({required String currentUserId, required String blockedUserId}) async {
    await firestore.collection('users').doc(currentUserId).update({
      'blockedUserIds': FieldValue.arrayUnion([blockedUserId])
    });
  }

  Future<void> reportItem({
    required String reporterId,
    required String targetId,
    required String targetType, // 'listing' or 'user'
    required String reason,
  }) async {
    final docRef = firestore.collection('reports').doc();
    await docRef.set({
      'id': docRef.id,
      'reporterId': reporterId,
      'targetId': targetId,
      'targetType': targetType,
      'reason': reason,
      'status': 'pending',
      'createdAt': Timestamp.now(),
    });
  }
}
