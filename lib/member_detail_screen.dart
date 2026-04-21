import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/navigation/app_page_route.dart';
import 'id_card_screen.dart';
import 'edit_member_screen.dart';
import 'services/sim_sms_service.dart';

class MemberDetailScreen extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> member;
  final bool isAdmin;

  const MemberDetailScreen({
    super.key,
    required this.member,
    required this.isAdmin,
  });

  Map<String, dynamic> get data => member.data();

  String textValue(String key) => (data[key] ?? "").toString();

  Future<void> deleteMember(BuildContext context) async {
    HapticFeedback.mediumImpact();
    await member.reference.delete();

    if (!context.mounted) return;

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Deleted Successfully")),
    );
  }

  Future<void> confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Member?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (!context.mounted) return;

    if (confirmed == true) {
      await deleteMember(context);
    }
  }

  Future<void> sendSms(BuildContext context) async {
    final name = textValue("name");
    final emergencyContact =
        data["emergencyContact"] is Map ? data["emergencyContact"] as Map : {};
    final emergencyMobile = (emergencyContact["mobile"] ?? "").toString().trim();

    if (emergencyMobile.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Emergency contact number not found")),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Send Emergency SMS?"),
        content: Text(
          "An emergency alert will be sent to $emergencyMobile for $name.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Send"),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    HapticFeedback.lightImpact();
    final sent = await SimSmsService.sendSMS(
      emergencyMobile,
      "Emergency alert from Senior Citizen Association for $name. Please contact them immediately.",
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent ? "Emergency SMS sent successfully" : "Could not send emergency SMS",
        ),
      ),
    );
  }

  Future<void> resetMemberPassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final mobile = textValue("mobile").replaceAll(RegExp(r"\D"), "");

    if (mobile.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Member mobile not found")),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Reset Password?"),
        content: const Text(
          "This will reset the member password to 1234.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Reset"),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      HapticFeedback.lightImpact();
      await member.reference.update({
        "password": "1234",
      });

      await FirebaseFirestore.instance.collection("users").doc(mobile).set({
        "mobile": mobile,
        "password": "1234",
        "role": "user",
        "memberId": member.id,
      }, SetOptions(merge: true));

      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Member password reset to 1234")),
      );
    } catch (_) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Could not reset member password")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spouse = data["spouse"] is Map ? data["spouse"] as Map : {};
    final medical = data["medical"] is Map ? data["medical"] as Map : {};
    final emergencyContact =
        data["emergencyContact"] is Map ? data["emergencyContact"] as Map : {};
    final children = data["children"] is List ? data["children"] as List : [];
    final grandchildren =
        data["grandchildren"] is List ? data["grandchildren"] as List : [];
    final photoUrl = (data["photoUrl"] ?? "").toString().trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Member Details"),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                AppPageRoute.push(
                  context,
                  EditMemberScreen(member: member),
                );
              },
            ),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => confirmDelete(context),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Center(
              child: Hero(
                tag: 'member-avatar-${member.id}',
                child: CircleAvatar(
                  radius: 46,
                  backgroundImage:
                      photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                  child: photoUrl.isEmpty ? const Icon(Icons.person, size: 44) : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _detailLine("Registration No", textValue("registrationNo")),
            _detailLine("Name", textValue("name")),
            _detailLine("Mobile", textValue("mobile")),
            _detailLine("Blood Group", textValue("bloodGroup")),
            _detailLine("Address", textValue("address")),
            _detailLine("DOB", textValue("dob")),
            const Divider(),
            _detailLine("Emergency Contact", (emergencyContact["name"] ?? "").toString()),
            _detailLine(
              "Emergency Number",
              (emergencyContact["mobile"] ?? "").toString(),
            ),
            const Divider(),
            _detailLine("Occupation", textValue("occupation")),
            _detailLine("Retirement Date", textValue("retirementDate")),
            const Divider(),
            _detailLine("Marriage Date", textValue("marriageDate")),
            _detailLine("Spouse Name", (spouse["name"] ?? "").toString()),
            _detailLine("Spouse DOB", (spouse["dob"] ?? "").toString()),
            const Divider(),
            _detailLine("Diseases", (medical["diseases"] ?? "").toString()),
            _detailLine("Medications", (medical["medications"] ?? "").toString()),
            const Divider(),
            _familySection("Children", children, emptyText: "No children added"),
            const SizedBox(height: 12),
            _familySection(
              "Grandchildren",
              grandchildren,
              emptyText: "No grandchildren added",
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                AppPageRoute.push(
                  context,
                  IdCardScreen(data: data),
                );
              },
              icon: const Icon(Icons.badge),
              label: const Text("View ID Card"),
            ),
            if (isAdmin) const SizedBox(height: 20),
            if (isAdmin)
              ElevatedButton(
                onPressed: () => resetMemberPassword(context),
                child: const Text("Reset Password"),
              ),
            if (isAdmin) const SizedBox(height: 12),
            if (isAdmin)
              ElevatedButton(
                onPressed: () => sendSms(context),
                child: const Text("Send Emergency SMS (SIM)"),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        "$label: $value",
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _familySection(String title, List<dynamic> people, {required String emptyText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        const SizedBox(height: 8),
        if (people.isEmpty) Text(emptyText),
        ...people.map((person) {
          if (person is! Map) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              "${person["name"] ?? ""} - ${person["relation"] ?? ""} (${person["dob"] ?? ""})",
            ),
          );
        }),
      ],
    );
  }
}
