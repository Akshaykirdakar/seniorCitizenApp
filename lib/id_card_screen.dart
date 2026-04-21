import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class IdCardScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const IdCardScreen({
    super.key,
    required this.data,
  });

  @override
  State<IdCardScreen> createState() => _IdCardScreenState();
}

class _IdCardScreenState extends State<IdCardScreen> {
  final ScreenshotController _controller = ScreenshotController();
  bool _isSharing = false;

  String _value(String key) => (widget.data[key] ?? "").toString().trim();

  Future<void> _shareIdCard() async {
    if (_isSharing) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isSharing = true;
    });

    try {
      final image = await _controller.capture(pixelRatio: 2.5);
      if (image == null) {
        throw Exception("Could not capture ID card");
      }

      final file = await _writeImageToTemporaryFile(image);
      final memberName = _value("name").isEmpty ? "member" : _value("name");

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: "Senior Citizen Association ID Card for $memberName",
          subject: "Member ID Card",
        ),
      );

      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("ID card ready to share")),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Could not generate ID card image")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  Future<File> _writeImageToTemporaryFile(Uint8List image) async {
    final tempDir = await getTemporaryDirectory();
    final sanitizedName = _value("name").replaceAll(RegExp(r"[^a-zA-Z0-9]+"), "_");
    final file = File(
      "${tempDir.path}${Platform.pathSeparator}${sanitizedName.isEmpty ? "member" : sanitizedName}_id_card.png",
    );

    await file.writeAsBytes(image, flush: true);
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = _value("photoUrl");

    return Scaffold(
      appBar: AppBar(title: const Text("ID Card")),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Screenshot(
              controller: _controller,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0B5D6B), Color(0xFF0F8C8C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F5F3),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.badge,
                              color: Color(0xFF0B5D6B),
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Senior Citizen",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0B5D6B),
                                  ),
                                ),
                                Text(
                                  "Association Member ID",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF5D6C76),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: const Color(0xFFEAF2F4),
                        backgroundImage:
                            photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                        child: photoUrl.isEmpty
                            ? Text(
                                _value("name").isEmpty
                                    ? "M"
                                    : _value("name")[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0B5D6B),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _value("name").isEmpty ? "Member Name" : _value("name"),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _value("registrationNo").isEmpty
                            ? "Registration pending"
                            : "Reg No: ${_value("registrationNo")}",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5D6C76),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _IdCardField(
                        label: "Mobile",
                        value: _value("mobile"),
                      ),
                      _IdCardField(
                        label: "Blood Group",
                        value: _value("bloodGroup"),
                      ),
                      _IdCardField(
                        label: "Date of Birth",
                        value: _value("dob"),
                      ),
                      _IdCardField(
                        label: "Address",
                        value: _value("address"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSharing ? null : _shareIdCard,
              icon: Icon(_isSharing ? Icons.hourglass_top : Icons.share),
              label: Text(_isSharing ? "Preparing..." : "Share ID Card"),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdCardField extends StatelessWidget {
  final String label;
  final String value;

  const _IdCardField({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAFB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0B5D6B),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
