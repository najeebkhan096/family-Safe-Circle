/// Canonical Cloud Firestore collection and document paths.
abstract final class FirestorePaths {
  static const users = 'users';
  static const circles = 'circles';

  static String user(String userId) => '$users/$userId';

  static String circle(String circleId) => '$circles/$circleId';

  static String members(String circleId) => '${circle(circleId)}/members';
  static String member(String circleId, String userId) =>
      '${members(circleId)}/$userId';

  static String places(String circleId) => '${circle(circleId)}/places';
  static String place(String circleId, String placeId) =>
      '${places(circleId)}/$placeId';

  static String locations(String circleId) => '${circle(circleId)}/locations';
  static String location(String circleId, String userId) =>
      '${locations(circleId)}/$userId';
  static String locationPoints(String circleId, String userId) =>
      '${location(circleId, userId)}/points';
  static String locationPoint(String circleId, String userId, String pointId) =>
      '${locationPoints(circleId, userId)}/$pointId';

  /// Top-level invite lookup by code (client-first; replace with CF later).
  static const globalInvites = 'invites';
  static String globalInvite(String code) => '$globalInvites/$code';

  static String trips(String circleId) => '${circle(circleId)}/trips';
  static String trip(String circleId, String tripId) =>
      '${trips(circleId)}/$tripId';

  static String chats(String circleId) => '${circle(circleId)}/chats';
  static String chat(String circleId, String chatId) =>
      '${chats(circleId)}/$chatId';
  static String messages(String circleId, String chatId) =>
      '${chat(circleId, chatId)}/messages';
  static String message(String circleId, String chatId, String messageId) =>
      '${messages(circleId, chatId)}/$messageId';

  static String notifications(String userId) => '${user(userId)}/notifications';
  static String notification(String userId, String notificationId) =>
      '${notifications(userId)}/$notificationId';

  static String sos(String circleId) => '${circle(circleId)}/sos';
  static String sosEvent(String circleId, String sosId) =>
      '${sos(circleId)}/$sosId';

  static String invites(String circleId) => '${circle(circleId)}/invites';
  static String invite(String circleId, String inviteId) =>
      '${invites(circleId)}/$inviteId';

  static const friendRequests = 'friend_requests';
  static String friendRequest(String requestId) => '$friendRequests/$requestId';

  static const friendships = 'friendships';
  static String userFriends(String userId) => '$friendships/$userId/friends';
  static String friendship(String userId, String friendId) =>
      '${userFriends(userId)}/$friendId';

  static String circlePermissions(String userId) =>
      '${user(userId)}/circle_permissions';
  static String circlePermission(String userId, String circleId) =>
      '${circlePermissions(userId)}/$circleId';

  static const friendChats = 'friend_chats';
  static String friendChat(String pairId) => '$friendChats/$pairId';
  static String friendChatMessages(String pairId) =>
      '${friendChat(pairId)}/messages';
}
