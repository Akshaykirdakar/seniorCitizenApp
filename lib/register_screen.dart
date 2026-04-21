import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'core/navigation/app_page_route.dart';
import 'l10n/generated/app_localizations.dart';
import 'member_list_screen.dart';
import 'services/member_photo_service.dart';
import 'widgets/animated_button.dart';
import 'widgets/app_drawer.dart';
import 'widgets/member_photo_picker.dart';

class RegisterScreen extends StatefulWidget {
  final bool isAdmin;

  const RegisterScreen({super.key, required this.isAdmin});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _photoService = MemberPhotoService();

  final regNoController = TextEditingController();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();
  final emergencyNameController = TextEditingController();
  final emergencyMobileController = TextEditingController();
  final bloodController = TextEditingController();
  final addressController = TextEditingController();
  final dobController = TextEditingController();
  final occupationController = TextEditingController();
  final retirementController = TextEditingController();
  final marriageController = TextEditingController();
  final spouseNameController = TextEditingController();
  final spouseDobController = TextEditingController();
  final diseaseController = TextEditingController();
  final medicineController = TextEditingController();

  final List<Map<String, TextEditingController>> childControllers = [];
  final List<Map<String, TextEditingController>> grandchildControllers = [];

  XFile? _selectedPhoto;
  bool _isSaving = false;

  void addChild() {
    setState(() {
      childControllers.add(_createFamilyEntryControllers());
    });
  }

  void addGrandchild() {
    setState(() {
      grandchildControllers.add(_createFamilyEntryControllers());
    });
  }

  Future<void> _pickPhoto() async {
    final image = await _photoService.pickImageFromGallery();
    if (image == null || !mounted) return;

    setState(() {
      _selectedPhoto = image;
    });
  }

  Future<void> saveData() async {
    if (_isSaving) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final registrationNo = regNoController.text.trim();
    final name = nameController.text.trim();
    final mobile = mobileController.text.trim();
    final password = passwordController.text.trim();

    if (registrationNo.isEmpty || name.isEmpty || mobile.isEmpty || password.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Registration No, Name, Mobile and Password required"),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      String photoUrl = "";
      if (_selectedPhoto != null) {
        photoUrl = await _photoService.uploadMemberPhoto(
          memberKey: registrationNo.isNotEmpty ? registrationNo : mobile,
          imageFile: _selectedPhoto!,
        );
      }

      final memberRef = await _firestore.collection("members").add({
        "registrationNo": registrationNo,
        "name": name,
        "mobile": mobile,
        "password": password,
        "photoUrl": photoUrl,
        "emergencyContact": {
          "name": emergencyNameController.text.trim(),
          "mobile": emergencyMobileController.text.trim(),
        },
        "bloodGroup": bloodController.text.trim(),
        "address": addressController.text.trim(),
        "dob": dobController.text.trim(),
        "occupation": occupationController.text.trim(),
        "retirementDate": retirementController.text.trim(),
        "marriageDate": marriageController.text.trim(),
        "spouse": {
          "name": spouseNameController.text.trim(),
          "dob": spouseDobController.text.trim(),
        },
        "medical": {
          "diseases": diseaseController.text.trim(),
          "medications": medicineController.text.trim(),
        },
        "children": _familyEntriesFrom(childControllers),
        "grandchildren": _familyEntriesFrom(grandchildControllers),
        "createdAt": DateTime.now(),
      });

      if (mobile.isNotEmpty) {
        final userDoc = await _firestore.collection("users").doc(mobile).get();
        final existingRole = (userDoc.data()?["role"] ?? "").toString();

        if (existingRole != "admin") {
          await _firestore.collection("users").doc(mobile).set({
            "mobile": mobile,
            "password": password,
            "role": "user",
            "memberId": memberRef.id,
          }, SetOptions(merge: true));
        }
      }

      if (!mounted) return;

      HapticFeedback.mediumImpact();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.saveMember)),
      );
      AppPageRoute.replace(
        context,
        MemberListScreen(isAdmin: widget.isAdmin),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Could not save member")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Map<String, TextEditingController> _createFamilyEntryControllers() {
    return {
      "name": TextEditingController(),
      "relation": TextEditingController(),
      "dob": TextEditingController(),
    };
  }

  List<Map<String, String>> _familyEntriesFrom(
    List<Map<String, TextEditingController>> source,
  ) {
    return source
        .map(
          (entry) => {
            "name": entry["name"]!.text.trim(),
            "relation": entry["relation"]!.text.trim(),
            "dob": entry["dob"]!.text.trim(),
          },
        )
        .where((entry) => entry.values.any((value) => value.isNotEmpty))
        .toList();
  }

  void _disposeFamilyControllers(List<Map<String, TextEditingController>> items) {
    for (final item in items) {
      item["name"]!.dispose();
      item["relation"]!.dispose();
      item["dob"]!.dispose();
    }
  }

  Widget _buildFamilySection({
    required String title,
    required VoidCallback onAdd,
    required List<Map<String, TextEditingController>> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: onAdd,
          child: Text("Add $title"),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: item["name"],
                    decoration: const InputDecoration(labelText: "Name"),
                  ),
                  TextField(
                    controller: item["relation"],
                    decoration: const InputDecoration(labelText: "Relation"),
                  ),
                  TextField(
                    controller: item["dob"],
                    decoration: const InputDecoration(labelText: "DOB"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    regNoController.dispose();
    nameController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    emergencyNameController.dispose();
    emergencyMobileController.dispose();
    bloodController.dispose();
    addressController.dispose();
    dobController.dispose();
    occupationController.dispose();
    retirementController.dispose();
    marriageController.dispose();
    spouseNameController.dispose();
    spouseDobController.dispose();
    diseaseController.dispose();
    medicineController.dispose();
    _disposeFamilyControllers(childControllers);
    _disposeFamilyControllers(grandchildControllers);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.register)),
      drawer: AppDrawer(isAdmin: widget.isAdmin),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MemberPhotoPicker(
              selectedImage: _selectedPhoto,
              existingPhotoUrl: "",
              onPickImage: _pickPhoto,
              onRemoveImage: () {
                setState(() {
                  _selectedPhoto = null;
                });
              },
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: TextField(
                controller: regNoController,
                decoration: InputDecoration(labelText: l10n.registrationNo),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.name),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: TextField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l10n.mobile),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: l10n.password),
              ),
            ),
            TextField(
              controller: emergencyNameController,
              decoration: const InputDecoration(labelText: "Emergency Contact Name"),
            ),
            TextField(
              controller: emergencyMobileController,
              keyboardType: TextInputType.phone,
              decoration:
                  const InputDecoration(labelText: "Emergency Contact Number"),
            ),
            TextField(
              controller: bloodController,
              decoration: InputDecoration(labelText: l10n.bloodGroup),
            ),
            TextField(
              controller: addressController,
              decoration: InputDecoration(labelText: l10n.address),
            ),
            TextField(
              controller: dobController,
              decoration: InputDecoration(labelText: l10n.dob),
            ),
            const Divider(),
            TextField(
              controller: occupationController,
              decoration: InputDecoration(labelText: l10n.occupation),
            ),
            TextField(
              controller: retirementController,
              decoration: InputDecoration(labelText: l10n.retirementDate),
            ),
            const Divider(),
            TextField(
              controller: marriageController,
              decoration: InputDecoration(labelText: l10n.marriageDate),
            ),
            TextField(
              controller: spouseNameController,
              decoration: InputDecoration(labelText: l10n.spouseName),
            ),
            TextField(
              controller: spouseDobController,
              decoration: InputDecoration(labelText: l10n.spouseDob),
            ),
            const Divider(),
            TextField(
              controller: diseaseController,
              decoration: InputDecoration(labelText: l10n.diseases),
            ),
            TextField(
              controller: medicineController,
              decoration: InputDecoration(labelText: l10n.medications),
            ),
            const SizedBox(height: 20),
            _buildFamilySection(
              title: "Children",
              onAdd: addChild,
              items: childControllers,
            ),
            const SizedBox(height: 20),
            _buildFamilySection(
              title: "Grandchildren",
              onAdd: addGrandchild,
              items: grandchildControllers,
            ),
            const SizedBox(height: 20),
            AnimatedButton(
              onTap: _isSaving ? null : saveData,
              child: ElevatedButton(
                onPressed: null,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : Text(l10n.saveMember),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
