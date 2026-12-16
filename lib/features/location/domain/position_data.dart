import 'package:equatable/equatable.dart';

class PositionData extends Equatable {
  const PositionData({
    required this.lat,
    required this.lng,
    required this.altitude,
  });

  final double lat;
  final double lng;
  final double altitude;

  @override
  List<Object?> get props => [lat, lng, altitude];
}
