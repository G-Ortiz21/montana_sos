import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/fall_event.dart';
import '../domain/fall_event_repository.dart';
import 'fall_alert_state.dart';

class FallAlertCubit extends Cubit<FallAlertState> {
  FallAlertCubit(this._repository) : super(const FallAlertInitial()) {
    _subscription = _repository.watchNewEvents().listen(
      (event) => emit(FallAlertReceived(event)),
      onError: (Object error, StackTrace stackTrace) {
        emit(FallAlertError(error.toString()));
      },
    );
  }

  final FallEventRepository _repository;
  late final StreamSubscription<FallEvent> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
