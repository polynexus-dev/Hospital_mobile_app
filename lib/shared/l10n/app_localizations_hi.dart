// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => '192 हेल्थ सिस्टम';

  @override
  String get tagline => 'आपका स्वास्थ्य और तंदुरुस्ती, हमेशा जुड़े रहें।';

  @override
  String get signInTitle => 'अपने खाते में साइन इन करें';

  @override
  String get signInSubtitle =>
      'ओटीपी प्राप्त करने के लिए अपना मोबाइल नंबर दर्ज करें';

  @override
  String get mobileAddressLabel => 'मोबाइल नंबर';

  @override
  String get mobilePlaceholder => '10 अंकों का मोबाइल नंबर दर्ज करें';

  @override
  String get keepMeSignedIn => 'मुझे साइन इन रखें';

  @override
  String get encryptedSession => 'सुरक्षित सत्र';

  @override
  String get continueButton => 'आगे बढ़ें';

  @override
  String get secureEncryptedAccess => 'सुरक्षित, एन्क्रिप्टेड पहुंच';

  @override
  String get patientPortal => 'मरीज़ पोर्टल';

  @override
  String get doctorAndStaff => 'डॉक्टर और स्टाफ';

  @override
  String get patientClinicalAccess => 'मरीज़ और क्लिनिकल एक्सेस';

  @override
  String get verifyOtp => 'ओटीपी सत्यापित करें';

  @override
  String otpSentTo(String phone) {
    return '$phone पर भेजा गया 6 अंकों का ओटीपी दर्ज करें';
  }

  @override
  String get resendOtp => 'पुनः ओटीपी भेजें';

  @override
  String get verifyAndProceed => 'सत्यापित करें और आगे बढ़ें';

  @override
  String get completeProfile => 'प्रोफ़ाइल पूरा करें';

  @override
  String get firstName => 'पहला नाम';

  @override
  String get lastName => 'अंतिम नाम';

  @override
  String get dob => 'जन्म तिथि';

  @override
  String get gender => 'लिंग';

  @override
  String get email => 'ईमेल पता';

  @override
  String get saveProfile => 'प्रोफ़ाइल सहेजें';

  @override
  String get home => 'होम';

  @override
  String get doctors => 'डॉक्टर्स';

  @override
  String get appointments => 'अपॉइंटमेंट';

  @override
  String get records => 'रिकॉर्ड्स';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get designSystemTitle => '192 हेल्थ डिज़ाइन सिस्टम';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get confirm => 'पुष्टि करें';
}
