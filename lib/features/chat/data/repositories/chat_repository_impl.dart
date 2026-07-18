import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:familysafecircle/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);
  final ChatRemoteDataSource _remote;

  @override
  ResultStream<List<ChatMessageEntity>> watchMessages({
    required String circleId,
    required String chatId,
  }) =>
      guardResultStream(() => _remote.watchMessages(circleId, chatId));

  @override
  ResultFuture<ChatMessageEntity> sendMessage({
    required String circleId,
    required String chatId,
    required String senderId,
    required String text,
  }) =>
      guardResult(() => _remote.sendMessage(
            circleId: circleId,
            chatId: chatId,
            senderId: senderId,
            text: text,
          ));
}
