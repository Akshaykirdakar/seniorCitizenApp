import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class MemberExportResult {
  final String filePath;
  final int memberCount;

  const MemberExportResult({
    required this.filePath,
    required this.memberCount,
  });
}

class MemberExportService {
  MemberExportService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<MemberExportResult> exportMembersToExcel() async {
    final snapshot = await _firestore
        .collection("members")
        .orderBy("createdAt", descending: false)
        .get();

    final excel = Excel.createExcel();
    final sheet = excel["Members"];

    final headers = <String>[
      "Registration No",
      "Name",
      "Mobile Number",
      "Emergency Contact Name",
      "Emergency Contact Number",
      "Blood Group",
      "Address",
      "Date of Birth",
      "Occupation",
      "Retirement Date",
      "Marriage Date",
      "Photo URL",
      "Spouse Name",
      "Spouse DOB",
      "Medical Conditions",
      "Medications",
      "Children",
      "Grandchildren",
      "Created At",
    ];

    for (var index = 0; index < headers.length; index++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: index, rowIndex: 0))
          .value = TextCellValue(headers[index]);
    }

    for (var rowIndex = 0; rowIndex < snapshot.docs.length; rowIndex++) {
      final data = snapshot.docs[rowIndex].data();
      final spouse = data["spouse"] is Map<String, dynamic>
          ? data["spouse"] as Map<String, dynamic>
          : <String, dynamic>{};
      final medical = data["medical"] is Map<String, dynamic>
          ? data["medical"] as Map<String, dynamic>
          : <String, dynamic>{};
      final emergencyContact = data["emergencyContact"] is Map<String, dynamic>
          ? data["emergencyContact"] as Map<String, dynamic>
          : <String, dynamic>{};
      final children = data["children"] is List
          ? List<Map<String, dynamic>>.from(
              (data["children"] as List).whereType<Map>(),
            )
          : <Map<String, dynamic>>[];
      final grandchildren = data["grandchildren"] is List
          ? List<Map<String, dynamic>>.from(
              (data["grandchildren"] as List).whereType<Map>(),
            )
          : <Map<String, dynamic>>[];

      final rowValues = <String>[
        _stringValue(data["registrationNo"]),
        _stringValue(data["name"]),
        _stringValue(data["mobile"]),
        _stringValue(emergencyContact["name"]),
        _stringValue(emergencyContact["mobile"]),
        _stringValue(data["bloodGroup"]),
        _stringValue(data["address"]),
        _stringValue(data["dob"]),
        _stringValue(data["occupation"]),
        _stringValue(data["retirementDate"]),
        _stringValue(data["marriageDate"]),
        _stringValue(data["photoUrl"]),
        _stringValue(spouse["name"]),
        _stringValue(spouse["dob"]),
        _stringValue(medical["diseases"]),
        _stringValue(medical["medications"]),
        _flattenChildren(children),
        _flattenChildren(grandchildren),
        _formatDateValue(data["createdAt"]),
      ];

      for (var columnIndex = 0; columnIndex < rowValues.length; columnIndex++) {
        sheet
            .cell(
              CellIndex.indexByColumnRow(
                columnIndex: columnIndex,
                rowIndex: rowIndex + 1,
              ),
            )
            .value = TextCellValue(rowValues[columnIndex]);
      }
    }

    final tempDir = await getTemporaryDirectory();
    final fileName =
        "members_export_${DateFormat("yyyyMMdd_HHmmss").format(DateTime.now())}.xlsx";
    final file = File("${tempDir.path}${Platform.pathSeparator}$fileName");

    final bytes = excel.encode();
    if (bytes == null) {
      throw Exception("Could not generate Excel file");
    }

    await file.writeAsBytes(bytes, flush: true);

    return MemberExportResult(
      filePath: file.path,
      memberCount: snapshot.docs.length,
    );
  }

  Future<void> shareExportedFile(MemberExportResult result) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(result.filePath)],
        text: "Senior Citizen Association members export",
        subject: "Members Export",
      ),
    );
  }

  String _stringValue(dynamic value) => (value ?? "").toString().trim();

  String _flattenChildren(List<Map<String, dynamic>> children) {
    if (children.isEmpty) return "";

    return children
        .map((child) {
          final name = _stringValue(child["name"]);
          final relation = _stringValue(child["relation"]);
          final dob = _stringValue(child["dob"]);

          return [name, relation, dob]
              .where((part) => part.isNotEmpty)
              .join(" | ");
        })
        .where((entry) => entry.isNotEmpty)
        .join(" ; ");
  }

  String _formatDateValue(dynamic value) {
    if (value is Timestamp) {
      return DateFormat("dd-MM-yyyy HH:mm").format(value.toDate());
    }
    if (value is DateTime) {
      return DateFormat("dd-MM-yyyy HH:mm").format(value);
    }
    return _stringValue(value);
  }
}
