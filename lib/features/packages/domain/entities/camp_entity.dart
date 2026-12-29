import 'package:equatable/equatable.dart';

class CampEntity extends Equatable {
  final String id;
  final String title;
  final String date;
  final String time;
  final String location;
  final String organizer;
  final bool isFree;
  final List<String> services;

  const CampEntity({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.organizer,
    this.isFree = true,
    required this.services,
  });

  @override
  List<Object?> get props => [id, title, date, time, location, organizer, isFree, services];
}
