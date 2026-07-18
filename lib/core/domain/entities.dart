import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../utils/formatters.dart';

enum MemberStatus { online, driving, sos, paused, offline }

enum SharingMode { live, paused, invisible }

enum UserRole { parent, child, guardian, family }

enum SubscriptionTier { free, premium }

enum CircleType { family, friends, travel, custom }

enum FriendRequestStatus { pending, accepted, rejected }

class GeoPointEntity extends Equatable {
  const GeoPointEntity({required this.lat, required this.lng, this.timestamp});

  final double lat;
  final double lng;
  final DateTime? timestamp;

  @override
  List<Object?> get props => [lat, lng, timestamp];
}

class FamilyMember extends Equatable {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.initials,
    required this.color,
    required this.status,
    required this.place,
    this.lastSeen,
    required this.battery,
    required this.distanceKm,
    this.speedKmh,
    this.charging = false,
    this.latitude,
    this.longitude,
    this.role = UserRole.family,
    this.sharingMode = SharingMode.live,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String initials;
  final Color color;
  final MemberStatus status;
  final String place;
  final DateTime? lastSeen;
  final int battery;
  final double distanceKm;
  final int? speedKmh;
  final bool charging;
  final double? latitude;
  final double? longitude;
  final UserRole role;
  final SharingMode sharingMode;
  final String? avatarUrl;

  /// Normalized map fallback position until a real map projection is used.
  Offset get mapOffset {
    if (latitude == null || longitude == null) return const Offset(.5, .5);
    final x = ((longitude! + 180) / 360).clamp(0.05, 0.95).toDouble();
    final y = ((90 - latitude!) / 180).clamp(0.05, 0.95).toDouble();
    return Offset(x, y);
  }

  String get statusLine => switch (status) {
    MemberStatus.driving => 'Driving · ${speedKmh ?? 0} km/h',
    MemberStatus.paused => 'Sharing paused',
    MemberStatus.offline => 'Offline · ${_lastSeenLabel()}',
    MemberStatus.sos => 'SOS · needs help',
    MemberStatus.online => '$place · ${_lastSeenLabel()}',
  };

  String _lastSeenLabel() =>
      lastSeen == null ? 'unknown' : formatRelativeTime(lastSeen!);

  @override
  List<Object?> get props => [
    id,
    name,
    initials,
    color.toARGB32(),
    status,
    place,
    lastSeen,
    battery,
    distanceKm,
    speedKmh,
    charging,
    latitude,
    longitude,
    role,
    sharingMode,
    avatarUrl,
  ];
}

class SavedPlaceEntity extends Equatable {
  const SavedPlaceEntity({
    required this.id,
    required this.circleId,
    required this.name,
    required this.address,
    required this.location,
    this.radiusMeters = 150,
    this.iconKey,
    this.colorKey,
    this.notifyOnArrive = true,
    this.notifyOnLeave = true,
    this.createdAt,
  });

  final String id;
  final String circleId;
  final String name;
  final String address;
  final GeoPointEntity location;
  final double radiusMeters;
  final String? iconKey;
  final String? colorKey;
  final bool notifyOnArrive;
  final bool notifyOnLeave;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    circleId,
    name,
    address,
    location,
    radiusMeters,
    iconKey,
    colorKey,
    notifyOnArrive,
    notifyOnLeave,
    createdAt,
  ];
}

class TripEntity extends Equatable {
  const TripEntity({
    required this.id,
    required this.circleId,
    required this.memberId,
    required this.from,
    required this.to,
    required this.startedAt,
    this.endedAt,
    this.distanceKm,
    this.duration,
    this.safetyScore,
  });

  final String id;
  final String circleId;
  final String memberId;
  final String from;
  final String to;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double? distanceKm;
  final Duration? duration;
  final int? safetyScore;

  @override
  List<Object?> get props => [
    id,
    circleId,
    memberId,
    from,
    to,
    startedAt,
    endedAt,
    distanceKm,
    duration,
    safetyScore,
  ];
}

class AppNotificationEntity extends Equatable {
  const AppNotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.type,
    this.data = const {},
    this.readAt,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? type;
  final Map<String, String> data;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    body,
    createdAt,
    type,
    data,
    readAt,
  ];
}

class ChatMessageEntity extends Equatable {
  const ChatMessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.imageUrl,
    this.readBy = const [],
  });

  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final String? imageUrl;
  final List<String> readBy;

  @override
  List<Object?> get props => [
    id,
    chatId,
    senderId,
    text,
    sentAt,
    imageUrl,
    readBy,
  ];
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.phoneNumber,
    this.activeCircleId,
    this.circleIds = const [],
    this.subscriptionTier = SubscriptionTier.free,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final String? phoneNumber;
  final String? activeCircleId;
  final List<String> circleIds;
  final SubscriptionTier subscriptionTier;
  final DateTime? createdAt;

  /// Effective membership list (back-compat when circleIds was never written).
  List<String> get effectiveCircleIds {
    if (circleIds.isNotEmpty) return circleIds;
    final active = activeCircleId;
    if (active != null && active.isNotEmpty) return [active];
    return const [];
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    role,
    avatarUrl,
    phoneNumber,
    activeCircleId,
    circleIds,
    subscriptionTier,
    createdAt,
  ];
}

class CircleEntity extends Equatable {
  const CircleEntity({
    required this.id,
    required this.name,
    required this.ownerId,
    this.memberIds = const [],
    this.inviteCode,
    this.createdAt,
    this.subscriptionTier = SubscriptionTier.free,
    this.type = CircleType.family,
    this.imageUrl,
    this.colorKey,
  });

  final String id;
  final String name;
  final String ownerId;
  final List<String> memberIds;
  final String? inviteCode;
  final DateTime? createdAt;
  final SubscriptionTier subscriptionTier;
  final CircleType type;
  final String? imageUrl;
  final String? colorKey;

  String get defaultColorKey => colorKey ?? switch (type) {
        CircleType.family => 'teal',
        CircleType.friends => 'violet',
        CircleType.travel => 'warning',
        CircleType.custom => 'primary',
      };

  String get typeLabel => switch (type) {
        CircleType.family => 'Family',
        CircleType.friends => 'Friends',
        CircleType.travel => 'Travel',
        CircleType.custom => 'Custom',
      };

  @override
  List<Object?> get props => [
    id,
    name,
    ownerId,
    memberIds,
    inviteCode,
    createdAt,
    subscriptionTier,
    type,
    imageUrl,
    colorKey,
  ];
}

class FriendRequestEntity extends Equatable {
  const FriendRequestEntity({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    this.fromName,
    this.toName,
    this.createdAt,
  });

  final String id;
  final String fromUserId;
  final String toUserId;
  final FriendRequestStatus status;
  final String? fromName;
  final String? toName;
  final DateTime? createdAt;

  @override
  List<Object?> get props =>
      [id, fromUserId, toUserId, status, fromName, toName, createdAt];
}

class FriendshipEntity extends Equatable {
  const FriendshipEntity({
    required this.userId,
    required this.friendId,
    required this.friendName,
    this.friendAvatarUrl,
    this.since,
  });

  final String userId;
  final String friendId;
  final String friendName;
  final String? friendAvatarUrl;
  final DateTime? since;

  @override
  List<Object?> get props => [userId, friendId, friendName, friendAvatarUrl, since];
}

class CirclePermissionEntity extends Equatable {
  const CirclePermissionEntity({
    required this.circleId,
    required this.userId,
    this.mode = SharingMode.live,
    this.expiresAt,
  });

  final String circleId;
  final String userId;
  final SharingMode mode;
  final DateTime? expiresAt;

  bool get isLive {
    if (mode == SharingMode.paused || mode == SharingMode.invisible) {
      return false;
    }
    if (expiresAt != null && expiresAt!.isBefore(DateTime.now())) {
      return false;
    }
    return mode == SharingMode.live;
  }

  @override
  List<Object?> get props => [circleId, userId, mode, expiresAt];
}

class SosEvent extends Equatable {
  const SosEvent({
    required this.id,
    required this.circleId,
    required this.memberId,
    required this.createdAt,
    this.location,
    this.message,
    this.resolvedAt,
    this.resolvedBy,
  });

  final String id;
  final String circleId;
  final String memberId;
  final DateTime createdAt;
  final GeoPointEntity? location;
  final String? message;
  final DateTime? resolvedAt;
  final String? resolvedBy;

  bool get isResolved => resolvedAt != null;

  @override
  List<Object?> get props => [
    id,
    circleId,
    memberId,
    createdAt,
    location,
    message,
    resolvedAt,
    resolvedBy,
  ];
}
