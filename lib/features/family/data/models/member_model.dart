import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:flutter/material.dart';

class MemberModel {
  MemberModel({
    required this.id,
    required this.name,
    this.initials,
    this.colorValue,
    this.status = MemberStatus.offline,
    this.place = '',
    this.lastSeen,
    this.battery = 100,
    this.distanceKm = 0,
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
  final String? initials;
  final int? colorValue;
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

  factory MemberModel.fromFirestore(String id, Map<String, dynamic> data) {
    return MemberModel(
      id: id,
      name: data['name'] as String? ?? 'Member',
      initials: data['initials'] as String?,
      colorValue: data['color'] as int?,
      status: _status(data['status'] as String?),
      place: data['place'] as String? ?? '',
      lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
      battery: (data['battery'] as num?)?.toInt() ?? 100,
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      speedKmh: (data['speedKmh'] as num?)?.toInt(),
      charging: data['charging'] as bool? ?? false,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      role: _role(data['role'] as String?),
      sharingMode: _sharing(data['sharingMode'] as String?),
      avatarUrl: data['avatarUrl'] as String?,
    );
  }

  FamilyMember toEntity() {
    final color = colorValue != null ? Color(colorValue!) : colorFromSeed(id);
    return FamilyMember(
      id: id,
      name: name,
      initials: initials ?? initialsFromName(name),
      color: color,
      status: status,
      place: place,
      lastSeen: lastSeen,
      battery: battery,
      distanceKm: distanceKm,
      speedKmh: speedKmh,
      charging: charging,
      latitude: latitude,
      longitude: longitude,
      role: role,
      sharingMode: sharingMode,
      avatarUrl: avatarUrl,
    );
  }

  static MemberStatus _status(String? v) => switch (v) {
        'online' => MemberStatus.online,
        'driving' => MemberStatus.driving,
        'sos' => MemberStatus.sos,
        'paused' => MemberStatus.paused,
        _ => MemberStatus.offline,
      };

  static UserRole _role(String? v) => switch (v) {
        'parent' => UserRole.parent,
        'child' => UserRole.child,
        'guardian' => UserRole.guardian,
        _ => UserRole.family,
      };

  static SharingMode _sharing(String? v) => switch (v) {
        'paused' => SharingMode.paused,
        'invisible' => SharingMode.invisible,
        _ => SharingMode.live,
      };
}
