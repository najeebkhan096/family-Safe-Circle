import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/places/presentation/bloc/geofence_bloc.dart';
import 'package:familysafecircle/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

IconData _placeIcon(String? key) => switch (key) {
      'home' => Icons.home_rounded,
      'school' => Icons.school_rounded,
      'office' => Icons.apartment_rounded,
      'favorite' => Icons.favorite_rounded,
      _ => Icons.place_rounded,
    };

DateTimeRange _periodRange(int period, int offset) {
  final now = DateTime.now();
  if (period == 0) {
    final today = DateTime(now.year, now.month, now.day);
    final startOfThisWeek = today.subtract(Duration(days: today.weekday - 1));
    final start = startOfThisWeek.add(Duration(days: offset * 7));
    return DateTimeRange(start: start, end: start.add(const Duration(days: 7)));
  }
  final month = DateTime(now.year, now.month + offset, 1);
  return DateTimeRange(
    start: month,
    end: DateTime(month.year, month.month + 1, 1),
  );
}

String _periodLabel(int period, int offset) {
  final range = _periodRange(period, offset);
  if (period == 0) {
    final end = range.end.subtract(const Duration(days: 1));
    return '${DateFormat('MMM d').format(range.start)}–${DateFormat('d').format(end)}';
  }
  return DateFormat('MMMM yyyy').format(range.start);
}

List<TripEntity> _filterTrips(List<TripEntity> trips, int period, int offset) {
  final range = _periodRange(period, offset);
  return trips
      .where(
        (t) => !t.startedAt.isBefore(range.start) && t.startedAt.isBefore(range.end),
      )
      .toList();
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  var _period = 0;
  var _offset = 0;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      final circleId = auth.user.activeCircleId!;
      context.read<TripsBloc>().add(TripsWatchStarted(circleId));
      context.read<FamilyBloc>().add(FamilyWatchStarted(circleId));
      context.read<GeofenceBloc>().add(GeofenceWatchStarted(circleId));
    }
  }

  void _shareReport({
    required String periodLabel,
    required double totalKm,
    required int tripCount,
    required int placeCount,
    required Map<String, double> distanceByMember,
    required List<FamilyMember> members,
  }) {
    final buffer = StringBuffer()
      ..writeln('FamilySafeCircle Report — $periodLabel')
      ..writeln(
        '${totalKm.toStringAsFixed(0)} km · $tripCount trips · $placeCount places',
      );

    if (distanceByMember.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('Distance by member:');
      for (final entry in distanceByMember.entries) {
        final name = members
                .cast<FamilyMember?>()
                .firstWhere((m) => m!.id == entry.key, orElse: () => null)
                ?.name ??
            'Member';
        buffer.writeln('• $name: ${entry.value.toStringAsFixed(1)} km');
      }
    }

    Share.share(buffer.toString());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final periodLabel = _periodLabel(_period, _offset);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          BlocBuilder<TripsBloc, TripsState>(
            builder: (context, tripsState) {
              return BlocBuilder<FamilyBloc, FamilyState>(
                builder: (context, familyState) {
                  return BlocBuilder<GeofenceBloc, GeofenceState>(
                    builder: (context, geofenceState) {
                      final trips = tripsState is TripsLoaded ? tripsState.trips : const <TripEntity>[];
                      final members =
                          familyState is FamilyLoaded ? familyState.members : const <FamilyMember>[];
                      final places = geofenceState is GeofenceLoaded
                          ? geofenceState.places
                          : const <SavedPlaceEntity>[];
                      final filtered = _filterTrips(trips, _period, _offset);
                      final totalKm = filtered.fold<double>(
                        0,
                        (sum, trip) => sum + (trip.distanceKm ?? 0),
                      );
                      final distanceByMember = <String, double>{};
                      for (final trip in filtered) {
                        if (trip.distanceKm == null) continue;
                        distanceByMember.update(
                          trip.memberId,
                          (v) => v + trip.distanceKm!,
                          ifAbsent: () => trip.distanceKm!,
                        );
                      }

                      return IconButton(
                        onPressed: filtered.isEmpty
                            ? null
                            : () => _shareReport(
                                  periodLabel: periodLabel,
                                  totalKm: totalKm,
                                  tripCount: filtered.length,
                                  placeCount: places.length,
                                  distanceByMember: distanceByMember,
                                  members: members,
                                ),
                        icon: const Icon(Icons.ios_share_rounded),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TripsBloc, TripsState>(
        builder: (context, tripsState) {
          if (tripsState is TripsLoading || tripsState is TripsInitial) {
            return const LoadingView(message: 'Loading report…');
          }
          if (tripsState is TripsError) {
            return ErrorView(message: tripsState.message);
          }
          if (tripsState is! TripsLoaded) return const SizedBox.shrink();

          return BlocBuilder<FamilyBloc, FamilyState>(
            builder: (context, familyState) {
              return BlocBuilder<GeofenceBloc, GeofenceState>(
                builder: (context, geofenceState) {
                  final members = familyState is FamilyLoaded
                      ? familyState.members
                      : const <FamilyMember>[];
                  final places = geofenceState is GeofenceLoaded
                      ? geofenceState.places
                      : const <SavedPlaceEntity>[];
                  final filtered = _filterTrips(tripsState.trips, _period, _offset);

                  if (filtered.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(Sp.s20),
                      children: [
                        _PeriodControls(
                          period: _period,
                          offset: _offset,
                          periodLabel: periodLabel,
                          onPeriodChanged: (p) => setState(() {
                            _period = p;
                            _offset = 0;
                          }),
                          onPrevious: () => setState(() => _offset--),
                          onNext: () => setState(() => _offset++),
                        ),
                        const SizedBox(height: Sp.s32),
                        EmptyView(
                          title: 'No trips this ${_period == 0 ? 'week' : 'month'}',
                          subtitle: 'Activity will appear here once drives are recorded.',
                          icon: Icons.route_rounded,
                        ),
                      ],
                    );
                  }

                  final totalKm = filtered.fold<double>(
                    0,
                    (sum, trip) => sum + (trip.distanceKm ?? 0),
                  );
                  final distanceByMember = <String, double>{};
                  for (final trip in filtered) {
                    if (trip.distanceKm == null) continue;
                    distanceByMember.update(
                      trip.memberId,
                      (v) => v + trip.distanceKm!,
                      ifAbsent: () => trip.distanceKm!,
                    );
                  }
                  final maxDistance = distanceByMember.values.fold<double>(
                    0,
                    (max, v) => v > max ? v : max,
                  );
                  final activeMembers = members
                      .where((m) => distanceByMember.containsKey(m.id))
                      .toList();
                  final barColors = [t.primary, t.teal, t.violet, t.warning, t.success];

                  return ListView(
                    padding: const EdgeInsets.all(Sp.s20),
                    children: [
                      _PeriodControls(
                        period: _period,
                        offset: _offset,
                        periodLabel: periodLabel,
                        onPeriodChanged: (p) => setState(() {
                          _period = p;
                          _offset = 0;
                        }),
                        onPrevious: () => setState(() => _offset--),
                        onNext: () => setState(() => _offset++),
                      ),
                      const SizedBox(height: Sp.s20),
                      HaloCard(
                        padding: const EdgeInsets.all(Sp.s20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (activeMembers.isNotEmpty)
                              Row(
                                children: [
                                  for (var i = 0; i < activeMembers.length && i < 5; i++)
                                    Padding(
                                      padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                                      child: CircleAvatar(
                                        radius: 16,
                                        backgroundColor: activeMembers[i].color,
                                        child: Text(
                                          activeMembers[i].initials,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            if (activeMembers.isNotEmpty) const SizedBox(height: Sp.s16),
                            ShaderMask(
                              shaderCallback: (r) => t.aurora.createShader(r),
                              child: Text(
                                '${totalKm.toStringAsFixed(0)} km together this ${_period == 0 ? 'week' : 'month'}',
                                style: text.displaySmall!.copyWith(color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: Sp.s12),
                            Wrap(
                              spacing: Sp.s8,
                              children: [
                                _ReportChip(label: '${filtered.length} Trips'),
                                _ReportChip(label: '${places.length} Places'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Sp.s24),
                      const SectionHeader('Distance by member'),
                      const SizedBox(height: Sp.s12),
                      HaloCard(
                        child: distanceByMember.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(vertical: Sp.s8),
                                child: Text(
                                  'No distance recorded',
                                  style: TextStyle(color: t.textSecondary),
                                ),
                              )
                            : Column(
                                children: [
                                  for (var i = 0; i < distanceByMember.length; i++)
                                    Padding(
                                      padding: EdgeInsets.only(top: i == 0 ? 0 : Sp.s12),
                                      child: _BarRow(
                                        label: members
                                                .cast<FamilyMember?>()
                                                .firstWhere(
                                                  (m) => m!.id == distanceByMember.keys.elementAt(i),
                                                  orElse: () => null,
                                                )
                                                ?.name ??
                                            'Member',
                                        value: maxDistance > 0
                                            ? distanceByMember.values.elementAt(i) / maxDistance
                                            : 0,
                                        color: barColors[i % barColors.length],
                                      ),
                                    ),
                                ],
                              ),
                      ),
                      const SizedBox(height: Sp.s24),
                      const SectionHeader('Top places'),
                      const SizedBox(height: Sp.s12),
                      if (places.isEmpty)
                        HaloCard(
                          child: Text(
                            'No saved places yet',
                            style: TextStyle(color: t.textSecondary),
                          ),
                        )
                      else
                        for (final place in places)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Sp.s12),
                            child: HaloCard(
                              child: Row(
                                children: [
                                  IconTile(
                                    icon: _placeIcon(place.iconKey),
                                    colorKey: place.colorKey ?? 'primary',
                                    size: 40,
                                  ),
                                  const SizedBox(width: Sp.s12),
                                  Expanded(child: Text(place.name, style: text.titleSmall)),
                                  Text('saved place', style: text.bodySmall),
                                ],
                              ),
                            ),
                          ),
                      const SizedBox(height: Sp.s12),
                      HaloCard(
                        child: Row(
                          children: [
                            IconTile(
                              icon: Icons.celebration_rounded,
                              colorKey: 'success',
                              size: 40,
                            ),
                            const SizedBox(width: Sp.s12),
                            Expanded(
                              child: Text('No emergencies 🎉', style: text.titleSmall),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _PeriodControls extends StatelessWidget {
  const _PeriodControls({
    required this.period,
    required this.offset,
    required this.periodLabel,
    required this.onPeriodChanged,
    required this.onPrevious,
    required this.onNext,
  });

  final int period;
  final int offset;
  final String periodLabel;
  final ValueChanged<int> onPeriodChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Weekly')),
            ButtonSegment(value: 1, label: Text('Monthly')),
          ],
          selected: {period},
          onSelectionChanged: (s) => onPeriodChanged(s.first),
        ),
        const SizedBox(height: Sp.s16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(periodLabel, style: text.titleMedium),
            IconButton(
              onPressed: offset >= 0 ? null : onNext,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReportChip extends StatelessWidget {
  const _ReportChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: t.textSecondary,
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 10,
              backgroundColor: t.border,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
