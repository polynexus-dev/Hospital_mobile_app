import 'package:equatable/equatable.dart';

class PackageEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final double originalPrice;
  final double discountedPrice;
  final int testCount;
  final List<String> includedTests;
  final String targetGender;
  final String fastTimeHours;

  const PackageEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.originalPrice,
    required this.discountedPrice,
    required this.testCount,
    required this.includedTests,
    this.targetGender = 'All',
    this.fastTimeHours = '10-12 Hours',
  });

  double get discountPercent => (((originalPrice - discountedPrice) / originalPrice) * 100).roundToDouble();

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        originalPrice,
        discountedPrice,
        testCount,
        includedTests,
        targetGender,
        fastTimeHours,
      ];
}
