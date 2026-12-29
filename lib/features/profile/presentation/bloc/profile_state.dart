import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserEntity user;
  final List<FamilyMember> familyMembers;

  const ProfileLoaded({
    required this.user,
    required this.familyMembers,
  });

  @override
  List<Object?> get props => [user, familyMembers];
}

class ProfileActionSuccess extends ProfileState {
  final String message;
  const ProfileActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileFailureState extends ProfileState {
  final String message;
  const ProfileFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
