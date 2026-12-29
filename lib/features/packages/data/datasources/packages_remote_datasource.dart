import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/packages/domain/entities/camp_entity.dart';
import 'package:health192_patient/features/packages/domain/entities/package_entity.dart';

abstract class PackagesRemoteDataSource {
  Future<List<PackageEntity>> getPackages();
  Future<List<CampEntity>> getCamps();
  Future<void> bookPackage(String packageId, String date);
  Future<void> registerCamp(String campId);
}

class PackagesRemoteDataSourceImpl implements PackagesRemoteDataSource {
  final DioClient dioClient;

  PackagesRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<PackageEntity>> getPackages() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.packages);
      final list = response.data as List<dynamic>? ?? [];
      return list.map((e) => _mapPackage(e)).toList();
    } catch (_) {
      return _getMockPackages();
    }
  }

  @override
  Future<List<CampEntity>> getCamps() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.camps);
      final list = response.data as List<dynamic>? ?? [];
      return list.map((e) => _mapCamp(e)).toList();
    } catch (_) {
      return _getMockCamps();
    }
  }

  @override
  Future<void> bookPackage(String packageId, String date) async {
    await dioClient.dio.post(
      ApiEndpoints.packageBook(packageId),
      data: {'preferred_date': date},
    );
  }

  @override
  Future<void> registerCamp(String campId) async {
    await dioClient.dio.post(ApiEndpoints.campRegister(campId));
  }

  PackageEntity _mapPackage(dynamic e) {
    final tests = (e['included_tests'] as List<dynamic>?)?.map((t) => t.toString()).toList() ?? [];
    return PackageEntity(
      id: e['id']?.toString() ?? '1',
      title: e['title'] ?? 'Comprehensive Executive Health Checkup',
      description: e['description'] ?? 'Full body screening including cardiac, liver, kidney and lipid profile.',
      originalPrice: (e['original_price'] as num?)?.toDouble() ?? 4999.0,
      discountedPrice: (e['discounted_price'] as num?)?.toDouble() ?? 1999.0,
      testCount: (e['test_count'] as num?)?.toInt() ?? 64,
      includedTests: tests.isEmpty ? ['CBC', 'Lipid Profile', 'LFT', 'KFT', 'HbA1c', 'ECG'] : tests,
    );
  }

  CampEntity _mapCamp(dynamic e) {
    final services = (e['services'] as List<dynamic>?)?.map((s) => s.toString()).toList() ?? [];
    return CampEntity(
      id: e['id']?.toString() ?? '1',
      title: e['title'] ?? 'Free Diabetes & BP Mega Screening Camp',
      date: e['date'] ?? '2026-10-15',
      time: e['time'] ?? '09:00 AM - 02:00 PM',
      location: e['location'] ?? '192 Central OPD Hall A',
      organizer: e['organizer'] ?? '192 Community Health Foundation',
      isFree: e['is_free'] ?? true,
      services: services.isEmpty ? ['Blood Sugar Test', 'BP Check', 'Dietitian Consultation'] : services,
    );
  }

  List<PackageEntity> _getMockPackages() {
    return const [
      PackageEntity(
        id: 'pkg-1',
        title: '192 Master Health Checkup',
        description: 'Complete health evaluation with 72 parameters for adults.',
        originalPrice: 4500.0,
        discountedPrice: 1999.0,
        testCount: 72,
        includedTests: ['CBC', 'Lipid Profile', 'Liver Function', 'Kidney Function', 'HbA1c', 'Thyroid Profile', 'Vitamin D3'],
      ),
      PackageEntity(
        id: 'pkg-2',
        title: 'Senior Citizen Care Package',
        description: 'Tailored health assessment for elderly wellness and arthritis check.',
        originalPrice: 5999.0,
        discountedPrice: 2499.0,
        testCount: 84,
        includedTests: ['Complete Hemogram', 'Bone Health Index', 'ECG', 'TMT', 'Abdomen Ultrasound', 'Uric Acid'],
      ),
      PackageEntity(
        id: 'pkg-3',
        title: 'Women Wellness Screening',
        description: 'Comprehensive screening covering hormonal, bone and anemia profiles.',
        originalPrice: 3800.0,
        discountedPrice: 1499.0,
        testCount: 55,
        includedTests: ['Iron Studies', 'Calcium & Vit B12', 'Thyroid Panel', 'Pap Smear Consult', 'Serum Creatinine'],
      ),
    ];
  }

  List<CampEntity> _getMockCamps() {
    return const [
      CampEntity(
        id: 'camp-1',
        title: 'Free Cardiology & ECG Camp',
        date: '2026-10-10',
        time: '08:30 AM - 01:00 PM',
        location: '192 Central Hospital, Auditorium 2',
        organizer: '192 Heart Care Institute',
        services: ['Free ECG', 'Cardiologist Consultation', 'BP & Blood Sugar Check'],
      ),
      CampEntity(
        id: 'camp-2',
        title: 'Community Eye Checkup & Cataract Screening',
        date: '2026-10-22',
        time: '10:00 AM - 04:00 PM',
        location: 'Community Center, Bandra West',
        organizer: '192 Vision Trust',
        services: ['Refraction Test', 'Glaucoma Screening', 'Free Spectacles Distribution'],
      ),
    ];
  }
}
