import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/profile/domain/repositories/profile_repository.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_event.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;

  ProfileBloc({required this.repository}) : super(ProfileInitial()) {
    on<ProfileFetchRequested>(_onFetchProfile);
    on<ProfileUpdateRequested>(_onUpdateProfile);
    on<FamilyMembersFetchRequested>(_onFetchFamilyMembers);
    on<FamilyMemberAddRequested>(_onAddFamilyMember);
    on<FamilyMemberUpdateRequested>(_onUpdateFamilyMember);
    on<FamilyMemberDeleteRequested>(_onDeleteFamilyMember);
    on<PreferencesUpdateRequested>(_onUpdatePreferences);
  }

  Future<void> _onFetchProfile(
    ProfileFetchRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final userRes = await repository.getProfile();
    final familyRes = await repository.getFamilyMembers();

    userRes.fold(
      (failure) => emit(ProfileFailureState(failure.message)),
      (user) {
        final family = familyRes.getOrElse((_) => []);
        emit(ProfileLoaded(user: user, familyMembers: family));
      },
    );
  }

  Future<void> _onUpdateProfile(
    ProfileUpdateRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final res = await repository.updateProfile(event.data);
    res.fold(
      (failure) => emit(ProfileFailureState(failure.message)),
      (_) {
        emit(const ProfileActionSuccess('Profile updated successfully'));
        add(ProfileFetchRequested());
      },
    );
  }

  Future<void> _onFetchFamilyMembers(
    FamilyMembersFetchRequested event,
    Emitter<ProfileState> emit,
  ) async {
    add(ProfileFetchRequested());
  }

  Future<void> _onAddFamilyMember(
    FamilyMemberAddRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final res = await repository.addFamilyMember(event.data);
    res.fold(
      (failure) => emit(ProfileFailureState(failure.message)),
      (_) {
        emit(const ProfileActionSuccess('Family member added successfully'));
        add(ProfileFetchRequested());
      },
    );
  }

  Future<void> _onUpdateFamilyMember(
    FamilyMemberUpdateRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final res = await repository.updateFamilyMember(event.id, event.data);
    res.fold(
      (failure) => emit(ProfileFailureState(failure.message)),
      (_) {
        emit(const ProfileActionSuccess('Family member updated successfully'));
        add(ProfileFetchRequested());
      },
    );
  }

  Future<void> _onDeleteFamilyMember(
    FamilyMemberDeleteRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final res = await repository.deleteFamilyMember(event.id);
    res.fold(
      (failure) => emit(ProfileFailureState(failure.message)),
      (_) {
        emit(const ProfileActionSuccess('Family member removed'));
        add(ProfileFetchRequested());
      },
    );
  }

  Future<void> _onUpdatePreferences(
    PreferencesUpdateRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final res = await repository.updatePreferences({
      'language': event.language,
      'notifications_enabled': event.notificationsEnabled,
    });
    res.fold(
      (failure) => emit(ProfileFailureState(failure.message)),
      (_) {
        emit(const ProfileActionSuccess('Preferences updated'));
        add(ProfileFetchRequested());
      },
    );
  }
}
