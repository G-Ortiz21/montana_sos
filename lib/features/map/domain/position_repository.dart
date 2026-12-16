import '../../location/domain/position_data.dart';

abstract interface class PositionRepository {
  Stream<PositionData?> watchLast();
}
