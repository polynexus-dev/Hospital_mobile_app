import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/assistant/domain/entities/chat_message_entity.dart';
import 'package:health192_patient/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:health192_patient/features/assistant/presentation/bloc/assistant_event.dart';
import 'package:health192_patient/features/assistant/presentation/bloc/assistant_state.dart';

class AssistantBloc extends Bloc<AssistantEvent, AssistantState> {
  final AssistantRepository repository;
  final List<ChatMessageEntity> _messages = [];

  AssistantBloc({required this.repository}) : super(AssistantInitial()) {
    on<AssistantHistoryFetchRequested>(_onFetchHistory);
    on<AssistantSendMessageRequested>(_onSendMessage);
  }

  Future<void> _onFetchHistory(
    AssistantHistoryFetchRequested event,
    Emitter<AssistantState> emit,
  ) async {
    emit(AssistantLoading());
    final res = await repository.getChatHistory();
    res.fold(
      (failure) => emit(AssistantFailureState(failure.message)),
      (list) {
        _messages.clear();
        _messages.addAll(list);
        emit(AssistantLoaded(messages: List.from(_messages)));
      },
    );
  }

  Future<void> _onSendMessage(
    AssistantSendMessageRequested event,
    Emitter<AssistantState> emit,
  ) async {
    final userMsg = ChatMessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: event.text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);
    emit(AssistantLoaded(messages: List.from(_messages), isTyping: true));

    final res = await repository.sendMessage(event.text);
    res.fold(
      (failure) => emit(AssistantFailureState(failure.message)),
      (botReply) {
        _messages.add(botReply);
        emit(AssistantLoaded(messages: List.from(_messages), isTyping: false));
      },
    );
  }
}
