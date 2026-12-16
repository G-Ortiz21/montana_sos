import 'package:equatable/equatable.dart';

abstract class FallDetectionEvent extends Equatable {
  const FallDetectionEvent();
}

final class ReadingReceived extends FallDetectionEvent {
  const ReadingReceived(this.value);

  final double value;

  @override
  List<Object?> get props => [value];
}

final class ImOkPressed extends FallDetectionEvent {
  const ImOkPressed();

  @override
  List<Object?> get props => [];
}

final class CountdownTicked extends FallDetectionEvent {
  const CountdownTicked();

  @override
  List<Object?> get props => [];
}

final class CountdownFinished extends FallDetectionEvent {
  const CountdownFinished();

  @override
  List<Object?> get props => [];
}
