import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/assistant/domain/entities/chat_message_entity.dart';

abstract class AssistantRepository {
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory();
  Future<Either<Failure, ChatMessageEntity>> sendMessage(String text);
}
