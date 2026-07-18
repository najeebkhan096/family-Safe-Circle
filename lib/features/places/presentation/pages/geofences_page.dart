import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/places/presentation/bloc/geofence_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

IconData _placeIcon(String? key) => switch (key) {
      'home' => Icons.home_rounded,
      'school' => Icons.school_rounded,
      'office' => Icons.apartment_rounded,
      'favorite' => Icons.favorite_rounded,
      _ => Icons.place_rounded,
    };

class GeofencesPage extends StatefulWidget {
  const GeofencesPage({super.key});

  @override
  State<GeofencesPage> createState() => _GeofencesPageState();
}

class _GeofencesPageState extends State<GeofencesPage> {
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      context.read<GeofenceBloc>().add(GeofenceWatchStarted(auth.user.activeCircleId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Geofences')),
      body: BlocBuilder<GeofenceBloc, GeofenceState>(
        builder: (context, state) {
          if (state is GeofenceLoading || state is GeofenceInitial) {
            return const LoadingView(message: 'Loading geofences…');
          }
          if (state is GeofenceError) {
            return ErrorView(message: state.message);
          }
          if (state is! GeofenceLoaded) return const SizedBox.shrink();

          final places = state.places;
          if (places.isEmpty) {
            return const EmptyView(
              title: 'No geofences yet',
              subtitle: 'Saved places become geofences with arrival and departure alerts.',
              icon: Icons.fence_rounded,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(Sp.s20),
            children: [
              HaloCard(
                padding: const EdgeInsets.all(Sp.s20),
                child: Row(
                  children: [
                    IconTile(icon: Icons.fence_rounded, colorKey: 'violet', size: 48),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${places.length} active geofences', style: text.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            'Alerts fire when someone enters or leaves a zone.',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Zones'),
              const SizedBox(height: Sp.s12),
              for (final place in places) ...[
                _GeofenceTile(place: place),
                const SizedBox(height: Sp.s12),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.places),
        backgroundColor: t.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add zone', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _GeofenceTile extends StatelessWidget {
  const _GeofenceTile({required this.place});
  final SavedPlaceEntity place;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return HaloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: _placeIcon(place.iconKey),
                colorKey: place.colorKey ?? 'primary',
                size: 44,
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      place.address,
                      style: text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: 'Active',
                bg: t.successContainer,
                fg: t.success,
                dot: true,
              ),
            ],
          ),
          const SizedBox(height: Sp.s16),
          Row(
            children: [
              _GeofenceStat(
                icon: Icons.radio_button_checked_rounded,
                label: 'Radius',
                value: '${place.radiusMeters.round()} m',
              ),
              const SizedBox(width: Sp.s12),
              _GeofenceStat(
                icon: Icons.login_rounded,
                label: 'Arrive',
                value: place.notifyOnArrive ? 'On' : 'Off',
              ),
              const SizedBox(width: Sp.s12),
              _GeofenceStat(
                icon: Icons.logout_rounded,
                label: 'Leave',
                value: place.notifyOnLeave ? 'On' : 'Off',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GeofenceStat extends StatelessWidget {
  const _GeofenceStat({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Sp.s12, vertical: Sp.s8),
        decoration: BoxDecoration(
          color: t.bg,
          borderRadius: BorderRadius.circular(Rd.sm),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: t.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(label, style: TextStyle(fontSize: 10.5, color: t.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
