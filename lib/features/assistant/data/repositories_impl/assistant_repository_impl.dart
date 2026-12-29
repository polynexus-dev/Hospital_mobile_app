import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/assistant/data/datasources/assistant_remote_datasource.dart';
import 'package:health192_patient/features/assistant/domain/entities/chat_message_entity.dart';
import 'package:health192_patient/features/assistant/domain/repositories/assistant_repository.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  final AssistantRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AssistantRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory() async {
    try {
      final res = await remoteDataSource.getChatHistory();
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage(String text) async {
    try {
      final res = await remoteDataSource.sendMessage(text);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
