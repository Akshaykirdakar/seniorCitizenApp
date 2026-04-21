import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'core/navigation/app_page_route.dart';
import 'edit_member_screen.dart';
import 'services/session_service.dart';
import 'services/user_service.dart';
import 'widgets/animated_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _userService = UserService();
  bool _isLoading = true;
  QueryDocumentSnapshot<Map<String, dynamic>>? _member;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final session = await SessionService.load();
    final member = session == null
        ? null
        : await _userService.getCurrentMember(session.mobile);

    if (!mounted) return;

    setState(() {
      _member = member;
      _isLoading = false;
    });
  }

  String _value(Map<String, dynamic> data, String key) =>
      (data[key] ?? "").toString().trim();

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Profile")),
        body: const Center(child: CircularProgressIndicator(strokeWidth: 3)),
      );
    }

    if (_member == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Profile")),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              "Profile not found for the current mobile number. Please contact admin.",
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final data = _member!.data();
    final photoUrl = _value(data, "photoUrl");
    final emergencyContact =
        data["emergencyContact"] is Map ? data["emergencyContact"] as Map : {};

    return Scaffold(
      appBar: AppBar(title: const Text("My Profile")),
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Hero(
                tag: 'member-avatar-${_member!.id}',
                child: CircleAvatar(
                  radius: 46,
                  backgroundImage:
                      photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                  child: photoUrl.isEmpty
                      ? Text(
                          _value(data, "name").isEmpty
                              ? "M"
                              : _value(data, "name")[0].toUpperCase(),
                          style: const TextStyle(fontSize: 28),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _value(data, "name"),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              _value(data, "mobile"),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            _ProfileCard(
              title: "Basic Details",
              items: [
                _ProfileItem(label: "Registration No", value: _value(data, "registrationNo")),
                _ProfileItem(label: "Blood Group", value: _value(data, "bloodGroup")),
                _ProfileItem(label: "Date of Birth", value: _value(data, "dob")),
                _ProfileItem(label: "Address", value: _value(data, "address")),
              ],
            ),
            const SizedBox(height: 12),
            _ProfileCard(
              title: "Emergency Contact",
              items: [
                _ProfileItem(
                  label: "Name",
                  value: (emergencyContact["name"] ?? "").toString(),
                ),
                _ProfileItem(
                  label: "Mobile",
                  value: (emergencyContact["mobile"] ?? "").toString(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ProfileCard(
              title: "Additional Details",
              items: [
                _ProfileItem(label: "Occupation", value: _value(data, "occupation")),
                _ProfileItem(
                  label: "Retirement Date",
                  value: _value(data, "retirementDate"),
                ),
                _ProfileItem(
                  label: "Marriage Date",
                  value: _value(data, "marriageDate"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AnimatedButton(
              onTap: () async {
                await AppPageRoute.push(
                  context,
                  EditMemberScreen(member: _member!),
                );
                await _loadProfile();
              },
              child: FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.edit),
                label: const Text("Edit Profile"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String title;
  final List<_ProfileItem> items;

  const _ProfileCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        item.label,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text(item.value.isEmpty ? "-" : item.value),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileItem {
  final String label;
  final String value;

  const _ProfileItem({
    required this.label,
    required this.value,
  });
}
