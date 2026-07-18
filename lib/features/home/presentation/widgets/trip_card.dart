import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:flutter/material.dart';

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    this.member,
    this.width,
    this.onTap,
  });

  final TripEntity trip;
  final FamilyMember? member;
  final double? width;
  final VoidCallback? onTap;

  String get _meta {
    final parts = <String>[];
    parts.add(formatRelativeTime(trip.startedAt));
    final duration = trip.duration;
    if (duration != null && duration.inMinutes > 0) {
      parts.add('${duration.inMinutes} min');
    }
    final distance = trip.distanceKm;
    if (distance != null) {
      parts.add('${distance.toStringAsFixed(1)} km');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final score = trip.safetyScore ?? 0;
    final scoreColor = score >= 80 ? t.success : score >= 60 ? t.warning : t.error;
    return SizedBox(
      width: width,
      child: HaloCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: t.mapTint,
                borderRadius: BorderRadius.circular(Rd.sm),
              ),
              child: Icon(Icons.route_rounded, color: t.primary, size: 24),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${trip.from} → ${trip.to}',
                    style: text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${member?.name ?? 'Member'} · $_meta',
                    style: text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (score > 0) ...[
              const SizedBox(width: Sp.s8),
              SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: score / 100,
                      strokeWidth: 3.5,
                      backgroundColor: t.border,
                      color: scoreColor,
                    ),
                    Text(
                      '$score',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
