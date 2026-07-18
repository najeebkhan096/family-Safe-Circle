import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Real map canvas (OpenStreetMap) with Halo member pin overlays.
class HaloMap extends StatelessWidget {
  const HaloMap({
    super.key,
    this.members = const [],
    this.pinSize = 40,
    this.onPinTap,
    this.selected,
    this.center,
    this.zoom = 13,
    this.interactive = true,
    this.showMemberPins = true,
  });

  final List<FamilyMember> members;
  final double pinSize;
  final ValueChanged<FamilyMember>? onPinTap;
  final FamilyMember? selected;
  final LatLng? center;
  final double zoom;
  final bool interactive;
  final bool showMemberPins;

  static const _defaultCenter = LatLng(25.2048, 55.2708);

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final mapCenter = center ??
        (members.isNotEmpty &&
                members.first.latitude != null &&
                members.first.longitude != null
            ? LatLng(members.first.latitude!, members.first.longitude!)
            : _defaultCenter);

    return FlutterMap(
      options: MapOptions(
        initialCenter: mapCenter,
        initialZoom: zoom,
        interactionOptions: InteractionOptions(
          flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'familysafecircle',
        ),
        if (showMemberPins)
          MarkerLayer(
            markers: [
              for (final member in members)
                if (member.latitude != null && member.longitude != null)
                  Marker(
                    point: LatLng(member.latitude!, member.longitude!),
                    width: pinSize + 24,
                    height: pinSize + 24,
                    child: GestureDetector(
                      onTap: onPinTap == null ? null : () => onPinTap!(member),
                      child: AnimatedScale(
                        scale: selected == member ? 1.15 : 1,
                        duration: HaloMotion.base,
                        curve: HaloMotion.easeOutBack,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: t.e2,
                              ),
                              child: HaloRingAvatar(member: member, size: pinSize),
                            ),
                            if (member.status == MemberStatus.driving &&
                                member.speedKmh != null)
                              Container(
                                margin: const EdgeInsets.only(top: 3),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: t.warningContainer,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${member.speedKmh} km/h',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: t.warning,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
      ],
    );
  }
}

/// Branded map preview for cards — uses HaloMap when members have coords,
/// otherwise falls back to the stylized MockMap placeholder.
class MapPreview extends StatelessWidget {
  const MapPreview({
    super.key,
    this.members = const [],
    this.pinSize = 40,
    this.onPinTap,
    this.selected,
    this.interactive = false,
  });

  final List<FamilyMember> members;
  final double pinSize;
  final ValueChanged<FamilyMember>? onPinTap;
  final FamilyMember? selected;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final hasCoords = members.any(
      (m) => m.latitude != null && m.longitude != null,
    );
    if (hasCoords) {
      return HaloMap(
        members: members,
        pinSize: pinSize,
        onPinTap: onPinTap,
        selected: selected,
        interactive: interactive,
      );
    }
    return MockMap(
      members: members,
      pinSize: pinSize,
      onPinTap: onPinTap,
      selected: selected,
    );
  }
}
