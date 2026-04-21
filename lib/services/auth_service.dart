import 'package:cloud_firestore/cloud_firestore.dart';

class AuthResult {
  final bool ok;
  final String? role; // admin | user
  final String? errorMessage;

  const AuthResult._({required this.ok, this.role, this.errorMessage});

  factory AuthResult.success(String role) =>
      AuthResult._(ok: true, role: role);
  factory AuthResult.failure(String message) =>
      AuthResult._(ok: false, errorMessage: message);
}

class AuthService {
  AuthService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<AuthResult> loginUser({
    required String mobile,
    required String password,
  }) async {
    final normalizedMobile = _normalizeMobile(mobile);
    final trimmedPassword = password.trim();

    if (normalizedMobile.isEmpty) {
      return AuthResult.failure("Mobile is required");
    }
    if (trimmedPassword.isEmpty) {
      return AuthResult.failure("Password is required");
    }

    final memberDoc = await _getMemberByMobile(normalizedMobile);
    if (memberDoc == null) {
      return AuthResult.failure("User not found. Please contact admin.");
    }

    final data = memberDoc.data();
    final storedPassword = _fieldValue(data, "password").toString().trim();

    if (storedPassword.isEmpty) {
      return AuthResult.failure("Password not set. Please contact admin.");
    }
    if (storedPassword != trimmedPassword) {
      return AuthResult.failure("Invalid password");
    }

    return AuthResult.success("user");
  }

  Future<AuthResult> loginAdmin({
    required String mobile,
    required String password,
  }) async {
    final normalizedMobile = _normalizeMobile(mobile);
    final trimmedPassword = password.trim();

    if (normalizedMobile.isEmpty) {
      return AuthResult.failure("Mobile is required");
    }
    if (trimmedPassword.isEmpty) {
      return AuthResult.failure("Password is required");
    }

    final userDoc = await _getUserByMobile(normalizedMobile);
    if (userDoc == null) {
      return AuthResult.failure("Admin not found. Please contact support.");
    }

    final data = userDoc.data() ?? <String, dynamic>{};
    final role = _normalizedRole(_fieldValue(data, "role"));
    final storedPassword = _fieldValue(data, "password").toString().trim();

    if (role != "admin") {
      return AuthResult.failure("Not an admin account");
    }
    if (storedPassword.isEmpty || storedPassword != trimmedPassword) {
      return AuthResult.failure("Invalid password");
    }

    return AuthResult.success("admin");
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _getUserByMobile(
    String mobile,
  ) async {
    final candidates = <String>{mobile, mobile.trim()};
    final digitOnlyMobile = _digitsOnly(mobile);
    if (digitOnlyMobile.isNotEmpty) {
      candidates.add(digitOnlyMobile);
    }

    for (final candidate in candidates) {
      if (candidate.isEmpty) continue;

      final byId = await _firestore.collection("users").doc(candidate).get();
      if (byId.exists) return byId;
    }

    const mobileFieldCandidates = ["mobile", "mobile "];

    for (final fieldName in mobileFieldCandidates) {
      for (final candidate in candidates) {
        if (candidate.isEmpty) continue;

        final query = await _firestore
            .collection("users")
            .where(fieldName, isEqualTo: candidate)
            .limit(1)
            .get();
        if (query.docs.isNotEmpty) {
          return query.docs.first;
        }
      }
    }

    // Last-resort fallback for inconsistent Firestore typing, e.g. mobile saved
    // as a number in some documents and as a string in others.
    final allUsers = await _firestore.collection("users").get();
    for (final doc in allUsers.docs) {
      final storedMobile = _normalizeMobile(
        _fieldValue(doc.data(), "mobile")?.toString() ?? "",
      );
      if (storedMobile.isNotEmpty && candidates.contains(storedMobile)) {
        return doc;
      }
    }

    return null;
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _getMemberByMobile(
    String mobile,
  ) async {
    final normalizedMobile = _normalizeMobile(mobile);
    if (normalizedMobile.isEmpty) return null;

    final allMembers = await _firestore.collection("members").get();
    for (final doc in allMembers.docs) {
      final storedMobile = _normalizeMobile(
        _fieldValue(doc.data(), "mobile")?.toString() ?? "",
      );
      if (storedMobile == normalizedMobile) {
        return doc;
      }
    }

    return null;
  }

  String _normalizeMobile(String mobile) {
    final trimmed = mobile.trim();
    final digitsOnly = _digitsOnly(trimmed);
    return digitsOnly.isNotEmpty ? digitsOnly : trimmed;
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r"\D"), "");

  Object? _fieldValue(Map<String, dynamic>? data, String fieldName) {
    if (data == null || data.isEmpty) return null;
    if (data.containsKey(fieldName)) return data[fieldName];

    for (final entry in data.entries) {
      if (entry.key.trim().toLowerCase() == fieldName.toLowerCase()) {
        return entry.value;
      }
    }

    return null;
  }

  String _normalizedRole(Object? role) => (role ?? "").toString().trim().toLowerCase();
}
