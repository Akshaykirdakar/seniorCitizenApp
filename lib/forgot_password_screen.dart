import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final bool initialIsAdmin;

  const ForgotPasswordScreen({
    super.key,
    this.initialIsAdmin = false,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _firestore = FirebaseFirestore.instance;
  final mobileController = TextEditingController();
  final newPasswordController = TextEditingController();
  late final TabController _tabController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialIsAdmin ? 1 : 0,
    );
  }

  Future<void> resetPassword() async {
    if (_isSaving) return;

    final messenger = ScaffoldMessenger.of(context);
    final mobile = _normalizeMobile(mobileController.text);
    final newPassword = newPasswordController.text.trim();
    final isAdmin = _tabController.index == 1;

    if (mobile.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Mobile is required")),
      );
      return;
    }

    if (newPassword.length < 4) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Password must be at least 4 characters")),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (isAdmin) {
        final adminDoc = await _findUserByMobile(mobile);
        if (adminDoc == null) {
          messenger.showSnackBar(
            const SnackBar(content: Text("Admin account not found")),
          );
          return;
        }

        final adminData = adminDoc.data() ?? <String, dynamic>{};
        final role = (adminData["role"] ?? "").toString().trim().toLowerCase();
        if (role != "admin") {
          messenger.showSnackBar(
            const SnackBar(content: Text("This mobile is not an admin account")),
          );
          return;
        }

        await adminDoc.reference.set({
          "mobile": mobile,
          "password": newPassword,
          "role": "admin",
        }, SetOptions(merge: true));
      } else {
        final memberDoc = await _findMemberByMobile(mobile);
        if (memberDoc == null) {
          messenger.showSnackBar(
            const SnackBar(content: Text("Member account not found")),
          );
          return;
        }

        await memberDoc.reference.update({
          "password": newPassword,
        });

        await _firestore.collection("users").doc(mobile).set({
          "mobile": mobile,
          "password": newPassword,
          "role": "user",
          "memberId": memberDoc.id,
        }, SetOptions(merge: true));
      }

      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Password updated")),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Could not reset password")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _findUserByMobile(
    String mobile,
  ) async {
    final byId = await _firestore.collection("users").doc(mobile).get();
    if (byId.exists) return byId;

    final snapshot = await _firestore.collection("users").get();
    for (final doc in snapshot.docs) {
      if (_normalizeMobile((doc.data()["mobile"] ?? "").toString()) == mobile) {
        return doc;
      }
    }

    return null;
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _findMemberByMobile(
    String mobile,
  ) async {
    final snapshot = await _firestore.collection("members").get();
    for (final doc in snapshot.docs) {
      if (_normalizeMobile((doc.data()["mobile"] ?? "").toString()) == mobile) {
        return doc;
      }
    }

    return null;
  }

  String _normalizeMobile(String value) => value.replaceAll(RegExp(r"\D"), "");

  @override
  void dispose() {
    _tabController.dispose();
    mobileController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Forgot Password"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Member"),
            Tab(text: "Admin"),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Mobile"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "New Password"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSaving ? null : resetPassword,
              child: Text(_isSaving ? "Updating..." : "Reset Password"),
            ),
          ],
        ),
      ),
    );
  }
}
