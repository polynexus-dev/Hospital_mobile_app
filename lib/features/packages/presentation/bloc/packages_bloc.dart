import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/packages/domain/repositories/packages_repository.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_event.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_state.dart';

class PackagesBloc extends Bloc<PackagesEvent, PackagesState> {
  final PackagesRepository repository;

  PackagesBloc({required this.repository}) : super(PackagesInitial()) {
    on<PackagesFetchRequested>(_onFetchPackages);
    on<CampsFetchRequested>(_onFetchCamps);
    on<BookPackageRequested>(_onBookPackage);
    on<RegisterCampRequested>(_onRegisterCamp);
  }

  Future<void> _onFetchPackages(
    PackagesFetchRequested event,
    Emitter<PackagesState> emit,
  ) async {
    emit(PackagesLoading());
    final res = await repository.getPackages();
    res.fold(
      (failure) => emit(PackagesFailureState(failure.message)),
      (list) => emit(PackagesLoaded(list)),
    );
  }

  Future<void> _onFetchCamps(
    CampsFetchRequested event,
    Emitter<PackagesState> emit,
  ) async {
    emit(PackagesLoading());
    final res = await repository.getCamps();
    res.fold(
      (failure) => emit(PackagesFailureState(failure.message)),
      (list) => emit(CampsLoaded(list)),
    );
  }

  Future<void> _onBookPackage(
    BookPackageRequested event,
    Emitter<PackagesState> emit,
  ) async {
    emit(PackagesLoading());
    final res = await repository.bookPackage(event.packageId, event.date);
    res.fold(
      (failure) => emit(PackagesFailureState(failure.message)),
      (_) {
        emit(const PackageActionSuccess('Health Package booked! Sample collection scheduled.'));
        add(const PackagesFetchRequested());
      },
    );
  }

  Future<void> _onRegisterCamp(
    RegisterCampRequested event,
    Emitter<PackagesState> emit,
  ) async {
    emit(PackagesLoading());
    final res = await repository.registerCamp(event.campId);
    res.fold(
      (failure) => emit(PackagesFailureState(failure.message)),
      (_) {
        emit(const PackageActionSuccess('Free Camp Registration Confirmed! QR Gate pass generated.'));
        add(const CampsFetchRequested());
      },
    );
  }
}
