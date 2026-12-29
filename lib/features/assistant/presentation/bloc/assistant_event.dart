import 'package:equatable/equatable.dart';

abstract class AssistantEvent extends Equatable {
  const AssistantEvent();

  @override
  List<Object?> get props => [];
}

class AssistantHistoryFetchRequested extends AssistantEvent {
  const AssistantHistoryFetchRequested();
}

class AssistantSendMessageRequested extends AssistantEvent {
  final String text;
  const AssistantSendMessageRequested(this.text);

  @override
  List<Object?> get props => [text];
}
