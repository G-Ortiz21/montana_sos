import 'package:equatable/equatable.dart';

import '../domain/fall_event.dart';

sealed class FallAlertState extends Equatable {
  const FallAlertState();
}

final class FallAlertInitial extends FallAlertState {
  const FallAlertInitial();

  @override
  List<Object?> get props => [];
}

final class FallAlertReceived extends FallAlertState {
  const FallAlertReceived(this.event);

  final FallEvent event;

  @override
  List<Object?> get props => [event];
}

final class FallAlertError extends FallAlertState {
  const FallAlertError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
