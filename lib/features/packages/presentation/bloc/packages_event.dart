import 'package:equatable/equatable.dart';

abstract class PackagesEvent extends Equatable {
  const PackagesEvent();

  @override
  List<Object?> get props => [];
}

class PackagesFetchRequested extends PackagesEvent {
  const PackagesFetchRequested();
}

class CampsFetchRequested extends PackagesEvent {
  const CampsFetchRequested();
}

class BookPackageRequested extends PackagesEvent {
  final String packageId;
  final String date;

  const BookPackageRequested({required this.packageId, required this.date});

  @override
  List<Object?> get props => [packageId, date];
}

class RegisterCampRequested extends PackagesEvent {
  final String campId;
  const RegisterCampRequested(this.campId);

  @override
  List<Object?> get props => [campId];
}
