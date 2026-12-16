import '../../../core/result.dart';
import 'fall_event.dart';

abstract interface class FallEventRepository {
  Stream<FallEvent> watchNewEvents();

  Future<Result<void>> save({
    double? lat,
    double? lng,
    required String status,
  });
}
