import 'package:equatable/equatable.dart';

sealed class LocationState extends Equatable {
  const LocationState();
}

final class LocationInitial extends LocationState {
  const LocationInitial();

  @override
  List<Object?> get props => [];
}

final class LocationGranted extends LocationState {
  const LocationGranted({this.errorMessage});

  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

final class LocationDenied extends LocationState {
  const LocationDenied({this.errorMessage});

  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}
