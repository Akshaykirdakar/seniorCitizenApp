import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupResult {
  final String filePath;
  final int membersCount;
  final int announcementsCount;
  final int usersCount;

  const BackupResult({
    required this.filePath,
    required this.membersCount,
    required this.announcementsCount,
    required this.usersCount,
  });
}

class RestoreResult {
  final int membersCount;
  final int announcementsCount;
  final int usersCount;

  const RestoreResult({
    required this.membersCount,
    required this.announcementsCount,
    required this.usersCount,
  });
}

class BackupRestoreService {
  BackupRestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<BackupResult> exportBackup() async {
    final members = await _serializeCollection("members");
    final announcements = await _serializeCollection("announcements");
    final users = await _serializeCollection("users");

    final payload = <String, dynamic>{
      "version": 1,
      "exportedAt": DateTime.now().toIso8601String(),
      "members": members,
      "announcements": announcements,
      "users": users,
    };

    final tempDir = await getTemporaryDirectory();
    final fileName =
        "senior_citizen_backup_${DateFormat("yyyyMMdd_HHmmss").format(DateTime.now())}.json";
    final file = File("${tempDir.path}${Platform.pathSeparator}$fileName");

    await file.writeAsString(
      const JsonEncoder.withIndent("  ").convert(payload),
      flush: true,
    );

    return BackupResult(
      filePath: file.path,
      membersCount: members.length,
      announcementsCount: announcements.length,
      usersCount: users.length,
    );
  }

  Future<void> shareBackup(BackupResult result) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(result.filePath)],
        text: "Senior Citizen Association backup",
        subject: "Association Backup",
      ),
    );
  }

  Future<RestoreResult?> importBackupFromPicker() async {
    final pick = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["json"],
      withData: true,
    );

    if (pick == null || pick.files.isEmpty) return null;

    final selected = pick.files.single;
    final jsonText = selected.bytes != null
        ? utf8.decode(selected.bytes!)
        : await File(selected.path!).readAsString();

    final decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException("Invalid backup file");
    }

    final members = _readCollectionItems(decoded["members"]);
    final announcements = _readCollectionItems(decoded["announcements"]);
    final users = _readCollectionItems(decoded["users"]);

    await _restoreCollection("members", members);
    await _restoreCollection("announcements", announcements);
    await _restoreCollection("users", users);

    return RestoreResult(
      membersCount: members.length,
      announcementsCount: announcements.length,
      usersCount: users.length,
    );
  }

  Future<List<Map<String, dynamic>>> _serializeCollection(String collection) async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs.map((doc) {
      return {
        "id": doc.id,
        "data": _encodeValue(doc.data()),
      };
    }).toList();
  }

  List<Map<String, dynamic>> _readCollectionItems(dynamic rawValue) {
    if (rawValue is! List) return <Map<String, dynamic>>[];
    return rawValue
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _restoreCollection(
    String collection,
    List<Map<String, dynamic>> items,
  ) async {
    for (final item in items) {
      final id = (item["id"] ?? "").toString();
      final data = item["data"];

      if (id.isEmpty || data is! Map) continue;

      await _firestore.collection(collection).doc(id).set(
            _decodeMap(Map<String, dynamic>.from(data)),
            SetOptions(merge: true),
          );
    }
  }

  dynamic _encodeValue(dynamic value) {
    if (value is Timestamp) {
      return {
        "_type": "timestamp",
        "value": value.toDate().toIso8601String(),
      };
    }
    if (value is DateTime) {
      return {
        "_type": "datetime",
        "value": value.toIso8601String(),
      };
    }
    if (value is Map) {
      return value.map(
        (key, mapValue) => MapEntry(key.toString(), _encodeValue(mapValue)),
      );
    }
    if (value is List) {
      return value.map(_encodeValue).toList();
    }
    return value;
  }

  Map<String, dynamic> _decodeMap(Map<String, dynamic> value) {
    return value.map(
      (key, mapValue) => MapEntry(key, _decodeValue(mapValue)),
    );
  }

  dynamic _decodeValue(dynamic value) {
    if (value is Map<String, dynamic>) {
      if (value["_type"] == "timestamp" || value["_type"] == "datetime") {
        return Timestamp.fromDate(DateTime.parse(value["value"] as String));
      }
      return _decodeMap(value);
    }
    if (value is List) {
      return value.map(_decodeValue).toList();
    }
    return value;
  }
}

