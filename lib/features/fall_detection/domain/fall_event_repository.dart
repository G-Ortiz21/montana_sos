import '../../../core/result.dart';

abstract interface class FallEventRepository {
  Future<Result<void>> save({
    double? lat,
    double? lng,
    required String status,
  });
}
