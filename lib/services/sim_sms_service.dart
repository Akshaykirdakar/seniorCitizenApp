import 'package:telephony/telephony.dart';

class SimSmsService {
  static final Telephony telephony = Telephony.instance;

  static Future<bool> sendSMS(String mobile, String message) async {
    final permissionsGranted = await telephony.requestPhoneAndSmsPermissions;

    if (permissionsGranted != true) {
      return false;
    }

    await telephony.sendSms(
      to: mobile,
      message: message,
    );

    return true;
  }

  static Future<int> sendBulkSMS(List<String> numbers, String message) async {
    final permissionsGranted = await telephony.requestPhoneAndSmsPermissions;

    if (permissionsGranted != true) {
      return 0;
    }

    var sentCount = 0;

    for (final number in numbers) {
      await telephony.sendSms(
        to: number,
        message: message,
      );
      sentCount++;

      await Future.delayed(const Duration(seconds: 2));
    }

    return sentCount;
  }
}
