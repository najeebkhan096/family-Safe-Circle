import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class ChatRepository {
  ResultStream<List<ChatMessageEntity>> watchMessages({
    required String circleId,
    required String chatId,
  });
  ResultFuture<ChatMessageEntity> sendMessage({
    required String circleId,
    required String chatId,
    required String senderId,
    required String text,
  });
}
