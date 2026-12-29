// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => '192 Health System';

  @override
  String get tagline => 'Your Health & Wellness, Always Connected.';

  @override
  String get signInTitle => 'Sign in to your account';

  @override
  String get signInSubtitle =>
      'Please enter your mobile number to receive an OTP';

  @override
  String get mobileAddressLabel => 'MOBILE NUMBER';

  @override
  String get mobilePlaceholder => 'Enter 10-digit mobile number';

  @override
  String get keepMeSignedIn => 'Keep me signed in';

  @override
  String get encryptedSession => 'Encrypted session';

  @override
  String get continueButton => 'Continue';

  @override
  String get secureEncryptedAccess => 'Secure, encrypted access';

  @override
  String get patientPortal => 'Patient Portal';

  @override
  String get doctorAndStaff => 'Doctor & Staff';

  @override
  String get patientClinicalAccess => 'Patient & Clinical Access';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String otpSentTo(String phone) {
    return 'Enter 6-digit OTP sent to $phone';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get verifyAndProceed => 'Verify & Proceed';

  @override
  String get completeProfile => 'Complete Profile';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get dob => 'Date of Birth';

  @override
  String get gender => 'Gender';

  @override
  String get email => 'Email Address';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get home => 'Home';

  @override
  String get doctors => 'Doctors';

  @override
  String get appointments => 'Appointments';

  @override
  String get records => 'Records';

  @override
  String get profile => 'Profile';

  @override
  String get designSystemTitle => '192 Health Design System';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';
}
