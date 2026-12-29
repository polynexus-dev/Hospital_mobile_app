import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileFetchRequested extends ProfileEvent {}

class ProfileUpdateRequested extends ProfileEvent {
  final Map<String, dynamic> data;
  const ProfileUpdateRequested(this.data);

  @override
  List<Object?> get props => [data];
}

class FamilyMembersFetchRequested extends ProfileEvent {}

class FamilyMemberAddRequested extends ProfileEvent {
  final Map<String, dynamic> data;
  const FamilyMemberAddRequested(this.data);

  @override
  List<Object?> get props => [data];
}

class FamilyMemberUpdateRequested extends ProfileEvent {
  final String id;
  final Map<String, dynamic> data;
  const FamilyMemberUpdateRequested({required this.id, required this.data});

  @override
  List<Object?> get props => [id, data];
}

class FamilyMemberDeleteRequested extends ProfileEvent {
  final String id;
  const FamilyMemberDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class PreferencesUpdateRequested extends ProfileEvent {
  final String language;
  final bool notificationsEnabled;
  const PreferencesUpdateRequested({
    required this.language,
    required this.notificationsEnabled,
  });

  @override
  List<Object?> get props => [language, notificationsEnabled];
}
