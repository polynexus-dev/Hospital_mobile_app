abstract class ApiEndpoints {
  // Authentication
  static const String sendOtp =
      '/auth/otp/send/';

  static const String verifyOtp =
      '/auth/otp/verify/';

  static const String refreshToken =
      '/auth/refresh/';

  static const String logout =
      '/auth/logout/';

  static const String registerDevice =
      '/devices/';

  // Profile & Family
  static const String profile =
      '/me/';

  static const String familyMembers =
      '/me/family/';

  static String familyMemberDetail(
      String id,
      ) =>
      '/me/family/$id/';

  static const String preferences =
      '/me/preferences/';

  // Hospitals & Doctors
  static const String hospitals =
      '/hospitals/';

  static String hospitalDetail(
      String id,
      ) =>
      '/hospitals/$id/';

  static const String departments =
      '/departments/';

  static const String doctors =
      '/doctors/';

  static String doctorDetail(
      String id,
      ) =>
      '/doctors/$id/';

  static String doctorSlots(
      String id,
      ) =>
      '/doctors/$id/slots/';

  // Appointments
  static const String appointments =
      '/appointments/';

  static String appointmentDetail(
      String id,
      ) =>
      '/appointments/$id/';

  static String appointmentReschedule(
      String id,
      ) =>
      '/appointments/$id/reschedule/';

  static String appointmentCancel(
      String id,
      ) =>
      '/appointments/$id/cancel/';

  static String appointmentQueue(
      String id,
      ) =>
      '/appointments/$id/queue/';

  static String appointmentCheckin(
      String id,
      ) =>
      '/appointments/$id/checkin/';

  // Payments & Billing
  static const String paymentsInitiate =
      '/payments/initiate/';

  static const String paymentsVerify =
      '/payments/verify/';

  static const String bills =
      '/bills/';

  static const String payBill =
      '/bills/pay/';

  static String billDetail(
      String id,
      ) =>
      '/bills/$id/';

  static String billReceipt(
      String id,
      ) =>
      '/bills/$id/receipt/';

  // Medical Records
  static const String prescriptions =
      '/prescriptions/';

  static String prescriptionDetail(
      String id,
      ) =>
      '/prescriptions/$id/';

  static const String reports =
      '/reports/';

  static String reportFile(
      String id,
      ) =>
      '/reports/$id/file/';

  static const String visits =
      '/visits/';

  // GET  /documents/
  // Other Documents tab
  //
  // POST /documents/
  // Upload Report tab
  static const String documents =
      '/documents/';

  // Packages & Camps
  static const String packages =
      '/packages/';

  static String packageDetail(
      String id,
      ) =>
      '/packages/$id/';

  static String packageBook(
      String id,
      ) =>
      '/packages/$id/book/';

  static const String camps =
      '/camps/';

  static String campRegister(
      String id,
      ) =>
      '/camps/$id/register/';

  // Teleconsult
  static const String teleconsultSessions =
      '/teleconsult/sessions/';

  static String teleconsultToken(
      String id,
      ) =>
      '/teleconsult/sessions/$id/token/';

  // Support & Engagement
  static const String callbacks =
      '/callbacks/';

  static const String notifications =
      '/notifications/';

  static String notificationRead(
      String id,
      ) =>
      '/notifications/$id/read/';

  static const String feedback =
      '/feedback/';

  static const String assistantMessage =
      '/assistant/message/';

  // Insurance
  static const String insurance =
      '/insurance/';

  static String preauthStatus(
      String id,
      ) =>
      '/preauth/$id/status/';

  // Payments Webhook
  static const String paymentsWebhook =
      '/payments/webhook/';

  // Staff
  static const String staffPatients =
      '/patients/';

  // Privacy & Nominee
  static const String privacyNominees =
      '/privacy/nominees/';

  static String privacyNomineeDetail(
      String id,
      ) =>
      '/privacy/nominees/$id/';

  static String privacyNomineeVerify(
      String id,
      ) =>
      '/privacy/nominees/$id/verify/';
}