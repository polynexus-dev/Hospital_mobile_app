import 'package:equatable/equatable.dart';

class HospitalEntity extends Equatable {
  final String id;
  final String name;
  final String address;
  final String city;
  final String phone;
  final String? imageUrl;
  final double rating;

  const HospitalEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
    this.imageUrl,
    this.rating = 4.8,
  });

  @override
  List<Object?> get props => [id, name, address, city, phone, imageUrl, rating];
}
