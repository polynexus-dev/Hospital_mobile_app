import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/packages/domain/entities/camp_entity.dart';
import 'package:health192_patient/features/packages/domain/entities/package_entity.dart';

abstract class PackagesState extends Equatable {
  const PackagesState();

  @override
  List<Object?> get props => [];
}

class PackagesInitial extends PackagesState {}

class PackagesLoading extends PackagesState {}

class PackagesLoaded extends PackagesState {
  final List<PackageEntity> packages;
  const PackagesLoaded(this.packages);

  @override
  List<Object?> get props => [packages];
}

class CampsLoaded extends PackagesState {
  final List<CampEntity> camps;
  const CampsLoaded(this.camps);

  @override
  List<Object?> get props => [camps];
}

class PackageActionSuccess extends PackagesState {
  final String message;
  const PackageActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class PackagesFailureState extends PackagesState {
  final String message;
  const PackagesFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
