import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';

abstract interface class ChatRemoteDataSource {
  Stream<List<ChatMessageEntity>> watchMessages(String circleId, String chatId);
  Future<ChatMessageEntity> sendMessage({
    required String circleId,
    required String chatId,
    required String senderId,
    required String text,
  });
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<ChatMessageEntity>> watchMessages(String circleId, String chatId) {
    // Avoid composite-index dependency: sort client-side.
    return _firestore
        .collection(FirestorePaths.messages(circleId, chatId))
        .snapshots()
        .map((snap) {
      final messages = snap.docs.map((d) {
        final data = d.data();
        return ChatMessageEntity(
          id: d.id,
          chatId: chatId,
          senderId: data['senderId'] as String? ?? '',
          text: data['text'] as String? ?? '',
          sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          imageUrl: data['imageUrl'] as String?,
          readBy: List<String>.from(data['readBy'] ?? []),
        );
      }).toList()
        ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
      return messages;
    });
  }

  @override
  Future<ChatMessageEntity> sendMessage({
    required String circleId,
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    try {
      await _firestore.doc(FirestorePaths.chat(circleId, chatId)).set({
        'updatedAt': FieldValue.serverTimestamp(),
        'type': chatId == 'family' ? 'group' : 'dm',
      }, SetOptions(merge: true));

      final ref =
          _firestore.collection(FirestorePaths.messages(circleId, chatId)).doc();
      final message = ChatMessageEntity(
        id: ref.id,
        chatId: chatId,
        senderId: senderId,
        text: text,
        sentAt: DateTime.now(),
      );
      await ref.set({
        'senderId': senderId,
        'text': text,
        'sentAt': FieldValue.serverTimestamp(),
        'readBy': [senderId],
      });
      return message;
    } catch (e) {
      throw ServerException('Failed to send message: $e');
    }
  }
}
