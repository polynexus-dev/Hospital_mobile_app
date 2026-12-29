import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/core/config/env.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_shadows.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';
import 'package:health192_patient/shared/widgets/navigation/app_segmented_tabs.dart';

class ConsentNoticePage extends StatefulWidget {
  const ConsentNoticePage({super.key});

  @override
  State<ConsentNoticePage> createState() => _ConsentNoticePageState();
}

class _ConsentNoticePageState extends State<ConsentNoticePage> {
  String _selectedLang = 'en';
  bool _accepted = false;

  final Map<String, String> _noticeTexts = {
    'en': '''
DPDP ACT 2023 DATA PROCESSING & CONSENT NOTICE

1. Data Collected:
Personal identifiers (Name, Mobile, DOB, Email, National ID), clinical history, lab reports, prescriptions, and billing info.

2. Purpose of Processing:
- Providing healthcare services, doctor consultations, e-prescriptions.
- TPA & Insurance claim processing and billing.
- Emergency contact notifications and appointment reminders.

3. Statutory Rights:
You have the right to access, correct, erase your personal data, or nominate an individual under DPDP Act §14.

4. Grievance Officer Contact:
${Env.grievanceOfficerEmail} | Support: ${Env.supportPhone}
''',
    'hi': '''
डीपीडीपी अधिनियम 2023 डेटा प्रसंस्करण और सहमति नोटिस

1. एकत्र किया गया डेटा:
व्यक्तिगत पहचान (नाम, मोबाइल, जन्म तिथि, ईमेल, राष्ट्रीय आईडी), नैदानिक ​​इतिहास, लैब रिपोर्ट, नुस्खे और बिलिंग जानकारी।

2. प्रसंस्करण का उद्देश्य:
- स्वास्थ्य सेवाएँ, डॉक्टर परामर्श, ई-नुस्खे प्रदान करना।
- टीपीए और बीमा दावा प्रसंस्करण और बिलिंग।
- आपातकालीन संपर्क सूचनाएं और अपॉइंटमेंट रिमाइंडर।

3. वैधानिक अधिकार:
आपको अपना डेटा देखने, सुधारने, हटाने या नामांकित व्यक्ति जोड़ने का अधिकार है।

4. शिकायत अधिकारी संपर्क:
${Env.grievanceOfficerEmail} | सहायता: ${Env.supportPhone}
''',
    'mr': '''
डीपीडीपी कायदा २०२३ डेटा प्रक्रिया आणि संमती सूचना

१. गोळा केलेला डेटा:
वैयक्तिक ओळख (नाव, मोबाईल, जन्मतारीख, ईमेल), वैद्यकीय इतिहास, प्रयोगशाळा अहवाल, औषधोपचार आणि बिलिंग माहिती.

२. प्रक्रियेचा उद्देश:
- आरोग्य सेवा, डॉक्टर सल्लामसलत, ई-औषधपत्रे प्रदान करणे.
- विमा दावे आणि बिलिंग प्रक्रिया.
- आणीबाणीच्या संपर्काची माहिती देणे.

३. वैधानिक अधिकार:
तुम्हाला तुमच्या डेटावर ॲक्सेस मिळवण्याचा, दुरुस्त करण्याचा किंवा नॉमिनी नियुक्त करण्याचा अधिकार आहे.

४. तक्रार निवारण अधिकारी संपर्क:
${Env.grievanceOfficerEmail} | सपोर्ट: ${Env.supportPhone}
''',
  };

  void _onAccept() {
    if (!_accepted) {
      AppSnackBar.showError(context, 'Please accept the consent terms to proceed');
      return;
    }
    context.read<AuthBloc>().add(AuthConsentAcceptedRequested());
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(title: 'Data Consent Notice', showBack: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSegmentedTabs<String>(
              selectedValue: _selectedLang,
              items: const [
                AppSegmentTabItem(value: 'en', label: 'English'),
                AppSegmentTabItem(value: 'hi', label: 'हिंदी'),
                AppSegmentTabItem(value: 'mr', label: 'मराठी'),
              ],
              onTabSelected: (lang) => setState(() => _selectedLang = lang),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.borderRadiusCard,
                border: Border.all(color: AppColors.border, width: 1),
                boxShadow: AppShadows.softCard,
              ),
              child: Text(
                _noticeTexts[_selectedLang] ?? _noticeTexts['en']!,
                style: AppTextStyles.body(color: AppColors.textPrimary).copyWith(height: 1.6),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _accepted,
                    activeColor: AppColors.primaryDark,
                    onChanged: (v) => setState(() => _accepted = v ?? false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'I have read and accept the DPDP data processing & privacy notice.',
                    style: AppTextStyles.bodySmall(color: AppColors.textPrimary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            AppPrimaryButton(
              label: 'Accept & Proceed',
              onPressed: _onAccept,
            ),
          ],
        ),
      ),
    );
  }
}
