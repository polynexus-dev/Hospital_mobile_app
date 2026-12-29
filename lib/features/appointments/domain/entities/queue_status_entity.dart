import 'package:equatable/equatable.dart';

class QueueStatusEntity extends Equatable {
  final int currentToken;
  final int yourToken;
  final int estimatedWaitMinutes;
  final String statusMessage;

  const QueueStatusEntity({
    required this.currentToken,
    required this.yourToken,
    required this.estimatedWaitMinutes,
    required this.statusMessage,
  });

  int get remainingPatients => (yourToken - currentToken).clamp(0, 99);

  @override
  List<Object?> get props => [currentToken, yourToken, estimatedWaitMinutes, statusMessage];
}
