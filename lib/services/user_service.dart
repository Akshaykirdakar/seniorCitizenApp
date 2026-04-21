import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> getCurrentMember(
    String mobile,
  ) async {
    final normalizedMobile = _normalizeMobile(mobile);
    if (normalizedMobile.isEmpty) return null;

    final snapshot = await _firestore.collection("members").get();

    for (final doc in snapshot.docs) {
      final storedMobile = _normalizeMobile((doc.data()["mobile"] ?? "").toString());
      if (storedMobile == normalizedMobile) {
        return doc;
      }
    }

    return null;
  }

  String _normalizeMobile(String mobile) =>
      mobile.replaceAll(RegExp(r"\D"), "").trim();
}
