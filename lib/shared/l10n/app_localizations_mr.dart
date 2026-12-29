// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => '१९२ हेल्थ सिस्टम';

  @override
  String get tagline => 'तुमचे आरोग्य आणि सुदृढता, नेहमी कनेक्ट केलेले.';

  @override
  String get signInTitle => 'तुमच्या खात्यात साइन इन करा';

  @override
  String get signInSubtitle =>
      'ओटीपी मिळवण्यासाठी तुमचा मोबाईल नंबर प्रविष्ट करा';

  @override
  String get mobileAddressLabel => 'मोबाईल नंबर';

  @override
  String get mobilePlaceholder => '१० अंकी मोबाईल नंबर प्रविष्ट करा';

  @override
  String get keepMeSignedIn => 'मला साइन इन ठेवा';

  @override
  String get encryptedSession => 'सुरक्षित सत्र';

  @override
  String get continueButton => 'पुढे चला';

  @override
  String get secureEncryptedAccess => 'सुरक्षित, एनक्रिप्टेड प्रवेश';

  @override
  String get patientPortal => 'पेशंट पोर्टल';

  @override
  String get doctorAndStaff => 'डॉक्टर आणि स्टाफ';

  @override
  String get patientClinicalAccess => 'पेशंट आणि क्लिनिकल ॲक्सेस';

  @override
  String get verifyOtp => 'ओटीपी सत्यापित करा';

  @override
  String otpSentTo(String phone) {
    return '$phone वर पाठवलेला ६ अंकी ओटीपी टाका';
  }

  @override
  String get resendOtp => 'पुन्हा ओटीपी पाठवा';

  @override
  String get verifyAndProceed => 'सत्यापित करा आणि पुढे जा';

  @override
  String get completeProfile => 'प्रोफाईल पूर्ण करा';

  @override
  String get firstName => 'पहिले नाव';

  @override
  String get lastName => 'आडनाव';

  @override
  String get dob => 'जन्मतारीख';

  @override
  String get gender => 'लिंग';

  @override
  String get email => 'ईमेल पत्ता';

  @override
  String get saveProfile => 'प्रोफाईल जतन करा';

  @override
  String get home => 'होम';

  @override
  String get doctors => 'डॉक्टर्स';

  @override
  String get appointments => 'अपॉइंटमेंट';

  @override
  String get records => 'रेकॉर्ड्स';

  @override
  String get profile => 'प्रोफाईल';

  @override
  String get designSystemTitle => '१९२ हेल्थ डिझाइन सिस्टम';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get confirm => 'खात्री करा';
}
