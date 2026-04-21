import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'services/member_photo_service.dart';
import 'widgets/member_photo_picker.dart';

class EditMemberScreen extends StatefulWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> member;

  const EditMemberScreen({super.key, required this.member});

  @override
  State<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends State<EditMemberScreen> {
  final _photoService = MemberPhotoService();

  final regNoController = TextEditingController();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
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
  String _existingPhotoUrl = "";
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final data = widget.member.data();
    final spouse = data["spouse"] is Map ? data["spouse"] as Map : {};
    final medical = data["medical"] is Map ? data["medical"] as Map : {};
    final emergencyContact =
        data["emergencyContact"] is Map ? data["emergencyContact"] as Map : {};
    final children = data["children"] is List ? data["children"] as List : [];
    final grandchildren =
        data["grandchildren"] is List ? data["grandchildren"] as List : [];

    regNoController.text = data["registrationNo"] ?? "";
    nameController.text = data["name"] ?? "";
    mobileController.text = data["mobile"] ?? "";
    emergencyNameController.text = emergencyContact["name"] ?? "";
    emergencyMobileController.text = emergencyContact["mobile"] ?? "";
    bloodController.text = data["bloodGroup"] ?? "";
    addressController.text = data["address"] ?? "";
    dobController.text = data["dob"] ?? "";
    occupationController.text = data["occupation"] ?? "";
    retirementController.text = data["retirementDate"] ?? "";
    marriageController.text = data["marriageDate"] ?? "";
    spouseNameController.text = spouse["name"] ?? "";
    spouseDobController.text = spouse["dob"] ?? "";
    diseaseController.text = medical["diseases"] ?? "";
    medicineController.text = medical["medications"] ?? "";
    _existingPhotoUrl = (data["photoUrl"] ?? "").toString();

    _populateFamilyControllers(children, childControllers);
    _populateFamilyControllers(grandchildren, grandchildControllers);
  }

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

  Future<void> updateData() async {
    if (_isSaving) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isSaving = true;
    });

    try {
      var photoUrl = _existingPhotoUrl;
      if (_selectedPhoto != null) {
        photoUrl = await _photoService.uploadMemberPhoto(
          memberKey: regNoController.text.trim().isNotEmpty
              ? regNoController.text.trim()
              : widget.member.id,
          imageFile: _selectedPhoto!,
        );
      }

      await widget.member.reference.update({
        "registrationNo": regNoController.text.trim(),
        "name": nameController.text.trim(),
        "mobile": mobileController.text.trim(),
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
      });

      if (!mounted) return;

      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text("Updated Successfully")),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text("Could not update member")),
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

  void _populateFamilyControllers(
    List<dynamic> items,
    List<Map<String, TextEditingController>> target,
  ) {
    for (final item in items) {
      if (item is! Map) continue;

      target.add({
        "name": TextEditingController(text: item["name"] ?? ""),
        "relation": TextEditingController(text: item["relation"] ?? ""),
        "dob": TextEditingController(text: item["dob"] ?? ""),
      });
    }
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
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Member")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MemberPhotoPicker(
              selectedImage: _selectedPhoto,
              existingPhotoUrl: _existingPhotoUrl,
              onPickImage: _pickPhoto,
              onRemoveImage: () {
                setState(() {
                  _selectedPhoto = null;
                  _existingPhotoUrl = "";
                });
              },
            ),
            TextField(
              controller: regNoController,
              decoration: const InputDecoration(labelText: "Registration No"),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Mobile"),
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
              decoration: const InputDecoration(labelText: "Blood Group"),
            ),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: "Address"),
            ),
            TextField(
              controller: dobController,
              decoration: const InputDecoration(labelText: "DOB"),
            ),
            const Divider(),
            TextField(
              controller: occupationController,
              decoration: const InputDecoration(labelText: "Occupation"),
            ),
            TextField(
              controller: retirementController,
              decoration: const InputDecoration(labelText: "Retirement Date"),
            ),
            const Divider(),
            TextField(
              controller: marriageController,
              decoration: const InputDecoration(labelText: "Marriage Date"),
            ),
            TextField(
              controller: spouseNameController,
              decoration: const InputDecoration(labelText: "Spouse Name"),
            ),
            TextField(
              controller: spouseDobController,
              decoration: const InputDecoration(labelText: "Spouse DOB"),
            ),
            const Divider(),
            TextField(
              controller: diseaseController,
              decoration: const InputDecoration(labelText: "Diseases"),
            ),
            TextField(
              controller: medicineController,
              decoration: const InputDecoration(labelText: "Medications"),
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
            ElevatedButton(
              onPressed: _isSaving ? null : updateData,
              child: Text(_isSaving ? "Saving..." : "Update"),
            ),
          ],
        ),
      ),
    );
  }
}

