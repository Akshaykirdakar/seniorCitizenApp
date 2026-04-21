// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Senior Citizen App';

  @override
  String get login => 'Login';

  @override
  String get member => 'Member';

  @override
  String get admin => 'Admin';

  @override
  String get password => 'Password';

  @override
  String get pleaseWait => 'Please wait...';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get totalMembers => 'Total Members';

  @override
  String get announcementsCount => 'Announcements';

  @override
  String get exportExcel => 'Export Members to Excel';

  @override
  String get exportingExcel => 'Exporting Excel...';

  @override
  String get exportFailed => 'Failed to export members';

  @override
  String get noMembersToExport => 'No members available to export';

  @override
  String membersExported(Object count) {
    return 'Excel export ready for $count members';
  }

  @override
  String get mobileRequired => 'Mobile number required';

  @override
  String get passwordRequired => 'Password required';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get register => 'Register Member';

  @override
  String get registrationNo => 'Registration No';

  @override
  String get name => 'Name';

  @override
  String get mobile => 'Mobile Number';

  @override
  String get bloodGroup => 'Blood Group';

  @override
  String get address => 'Address';

  @override
  String get dob => 'Date of Birth';

  @override
  String get occupation => 'Occupation';

  @override
  String get retirementDate => 'Retirement Date';

  @override
  String get marriageDate => 'Marriage Date';

  @override
  String get spouseName => 'Spouse Name';

  @override
  String get spouseDob => 'Spouse DOB';

  @override
  String get diseases => 'Diseases';

  @override
  String get medications => 'Medications';

  @override
  String get addChild => 'Add Child';

  @override
  String get childName => 'Child Name';

  @override
  String get relation => 'Relation';

  @override
  String get saveMember => 'Save Member';

  @override
  String get memberList => 'Member List';

  @override
  String get searchByNameOrMobile => 'Search by name or mobile';

  @override
  String get noMembersFound => 'No members found';

  @override
  String get announcement => 'Announcements';

  @override
  String get sendAnnouncement => 'Send Announcement';

  @override
  String get bulkSms => 'Bulk SMS';

  @override
  String get logout => 'Logout';

  @override
  String get switchLanguage => 'Switch Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get english => 'English';

  @override
  String get marathi => 'Marathi';

  @override
  String get enterMessage => 'Enter Message';

  @override
  String get send => 'Send';

  @override
  String get sendSmsToAll => 'Send SMS to All';

  @override
  String get sendToAllMembers => 'Send to All Members';

  @override
  String get sending => 'Sending...';

  @override
  String get messageRequired => 'Message required';
}
