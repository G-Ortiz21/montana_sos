import 'package:equatable/equatable.dart';

import '../../location/domain/position_data.dart';

class MapState extends Equatable {
  const MapState({this.position, this.errorMessage});

  final PositionData? position;
  final String? errorMessage;

  @override
  List<Object?> get props => [position, errorMessage];
}
