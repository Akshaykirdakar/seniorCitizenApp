import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'l10n/generated/app_localizations.dart';
import 'services/sim_sms_service.dart';
import 'widgets/app_drawer.dart';

class BulkSmsScreen extends StatefulWidget {
  const BulkSmsScreen({super.key});

  @override
  State<BulkSmsScreen> createState() => _BulkSmsScreenState();
}

class _BulkSmsScreenState extends State<BulkSmsScreen> {
  final messageController = TextEditingController();
  bool isSending = false;

  Future<void> sendToAll() async {
    final message = messageController.text.trim();

    if (message.isEmpty) {
      final l10n = AppLocalizations.of(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.messageRequired)),
      );
      return;
    }

    setState(() {
      isSending = true;
    });

    final snapshot = await FirebaseFirestore.instance.collection("members").get();
    final numbers = snapshot.docs
        .map((doc) => (doc.data()["mobile"] ?? "").toString().trim())
        .where((mobile) => mobile.isNotEmpty)
        .toList();

    final sentCount = await SimSmsService.sendBulkSMS(numbers, message);

    if (!mounted) return;

    setState(() {
      isSending = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("SMS sent to $sentCount members")),
    );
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
      appBar: AppBar(title: Text(l10n.sendSmsToAll)),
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
              onPressed: isSending ? null : sendToAll,
              child: Text(isSending ? l10n.sending : l10n.sendToAllMembers),
            ),
          ],
        ),
      ),
    );
  }
}
