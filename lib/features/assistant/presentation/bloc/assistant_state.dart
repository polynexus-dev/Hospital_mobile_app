import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/assistant/domain/entities/chat_message_entity.dart';

abstract class AssistantState extends Equatable {
  const AssistantState();

  @override
  List<Object?> get props => [];
}

class AssistantInitial extends AssistantState {}

class AssistantLoading extends AssistantState {}

class AssistantLoaded extends AssistantState {
  final List<ChatMessageEntity> messages;
  final bool isTyping;

  const AssistantLoaded({
    required this.messages,
    this.isTyping = false,
  });

  @override
  List<Object?> get props => [messages, isTyping];
}

class AssistantFailureState extends AssistantState {
  final String message;
  const AssistantFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
