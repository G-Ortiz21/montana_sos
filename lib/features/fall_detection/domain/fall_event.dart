import 'package:equatable/equatable.dart';

class FallEvent extends Equatable {
  const FallEvent({
    required this.id,
    required this.status,
    required this.createdAt,
    this.lat,
    this.lng,
  });

  final String id;
  final String status;
  final DateTime createdAt;
  final double? lat;
  final double? lng;

  @override
  List<Object?> get props => [id, status, createdAt, lat, lng];
}
