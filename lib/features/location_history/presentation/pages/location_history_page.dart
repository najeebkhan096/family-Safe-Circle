import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/features/location_history/presentation/bloc/location_history_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class LocationHistoryPage extends StatelessWidget {
  const LocationHistoryPage({
    super.key,
    required this.circleId,
    required this.memberId,
    this.memberName,
  });

  final String circleId;
  final String memberId;
  final String? memberName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LocationHistoryBloc>()
        ..add(
          LocationHistoryLoadRequested(
            circleId: circleId,
            memberId: memberId,
            day: DateTime.now(),
          ),
        ),
      child: _LocationHistoryView(
        circleId: circleId,
        memberId: memberId,
        memberName: memberName,
      ),
    );
  }
}

class _LocationHistoryView extends StatelessWidget {
  const _LocationHistoryView({
    required this.circleId,
    required this.memberId,
    this.memberName,
  });

  final String circleId;
  final String memberId;
  final String? memberName;

  Future<void> _pickDay(BuildContext context, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (picked == null || !context.mounted) return;
    context.read<LocationHistoryBloc>().add(
          LocationHistoryLoadRequested(
            circleId: circleId,
            memberId: memberId,
            day: picked,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(memberName == null ? 'Location history' : '${memberName!}’s history'),
      ),
      body: BlocBuilder<LocationHistoryBloc, LocationHistoryState>(
        builder: (context, state) {
          if (state is LocationHistoryLoading || state is LocationHistoryInitial) {
            return const LoadingView(message: 'Loading history…');
          }
          if (state is LocationHistoryError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<LocationHistoryBloc>().add(
                    LocationHistoryLoadRequested(
                      circleId: circleId,
                      memberId: memberId,
                      day: DateTime.now(),
                    ),
                  ),
            );
          }
          if (state is! LocationHistoryLoaded) return const SizedBox.shrink();

          final dayLabel = DateFormat.yMMMd().format(state.day);
          final members = state.points.isEmpty
              ? const <FamilyMember>[]
              : [
                  FamilyMember(
                    id: memberId,
                    name: memberName ?? 'Member',
                    initials: initialsFromName(memberName ?? 'M'),
                    color: colorFromSeed(memberId),
                    status: MemberStatus.online,
                    place: state.points.last.place ?? 'En route',
                    battery: 0,
                    distanceKm: 0,
                    latitude: state.points.last.location.lat,
                    longitude: state.points.last.location.lng,
                    lastSeen: state.points.last.location.timestamp,
                  ),
                ];

          return ListView(
            padding: const EdgeInsets.all(Sp.s20),
            children: [
              HaloCard(
                onTap: () => _pickDay(context, state.day),
                child: Row(
                  children: [
                    const IconTile(icon: Icons.calendar_today_rounded, colorKey: 'primary'),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dayLabel, style: text.titleSmall),
                          Text(
                            'Tap to change day',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: context.halo.textTertiary),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s16),
              ClipRRect(
                borderRadius: BorderRadius.circular(Rd.lg),
                child: SizedBox(
                  height: 200,
                  child: members.isEmpty
                      ? ColoredBox(
                          color: context.halo.mapTint,
                          child: const Center(child: Text('No route for this day')),
                        )
                      : HaloMap(members: members, interactive: false),
                ),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Timeline'),
              const SizedBox(height: Sp.s12),
              if (state.points.isEmpty)
                const EmptyView(
                  title: 'No locations yet',
                  subtitle: 'History appears as this person moves with sharing on.',
                  icon: Icons.route_rounded,
                )
              else
                HaloCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < state.points.length; i++)
                        _HistoryRow(
                          point: state.points[i],
                          last: i == state.points.length - 1,
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.point, required this.last});
  final LocationPoint point;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final time = point.location.timestamp == null
        ? '—'
        : DateFormat.jm().format(point.location.timestamp!);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: last ? t.primaryContainer : t.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: last ? t.primary : t.textSecondary,
                ),
              ),
              if (!last) Expanded(child: Container(width: 2, color: t.border)),
            ],
          ),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : Sp.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    point.place ??
                        '${point.location.lat.toStringAsFixed(4)}, ${point.location.lng.toStringAsFixed(4)}',
                    style: text.titleSmall,
                  ),
                  Text(time, style: text.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
