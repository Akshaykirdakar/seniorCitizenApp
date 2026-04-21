import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'l10n/generated/app_localizations.dart';
import 'widgets/app_drawer.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final messageController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> sendAnnouncement() async {
    if (messageController.text.trim().isEmpty) {
      return;
    }

    await _firestore.collection("announcements").add({
      "message": messageController.text.trim(),
      "createdAt": DateTime.now(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Announcement Sent")),
    );

    messageController.clear();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sendAnnouncement)),
      drawer: const AppDrawer(isAdmin: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.enterMessage,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendAnnouncement,
              child: Text(l10n.send),
            ),
          ],
        ),
      ),
    );
  }
}
