import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/map/domain/repositories/location_repository.dart';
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

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key});

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  String? _watchingCircleId;

  void _ensureWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null || circleId == _watchingCircleId) return;
    _watchingCircleId = circleId;
    context.read<GeofenceBloc>().add(GeofenceWatchStarted(circleId));
  }

  void _showPlaceSheet(BuildContext context, {SavedPlaceEntity? place}) {
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated || auth.user.activeCircleId == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => BlocProvider.value(
        value: context.read<GeofenceBloc>(),
        child: _PlaceSheet(
          place: place,
          circleId: auth.user.activeCircleId!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, auth) => _ensureWatch(auth),
      builder: (context, auth) {
        _ensureWatch(auth);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Places'),
            actions: [
              TextButton(
                onPressed: () => context.push(AppRoutes.geofences),
                child: Text(
                  'Geofences',
                  style: TextStyle(color: t.primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showPlaceSheet(context),
            backgroundColor: t.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_location_alt_rounded),
            label: const Text('Add place', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          body: BlocBuilder<GeofenceBloc, GeofenceState>(
            builder: (context, state) {
              if (state is GeofenceError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () {
                    _watchingCircleId = null;
                    _ensureWatch(auth);
                  },
                );
              }
              final places =
                  state is GeofenceLoaded ? state.places : const <SavedPlaceEntity>[];
              final loading =
                  state is GeofenceLoading || state is GeofenceInitial;

              return ListView(
                padding: const EdgeInsets.all(Sp.s20),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Rd.lg),
                    child: const SizedBox(height: 120, child: MapPreview()),
                  ),
                  if (loading) ...[
                    const SizedBox(height: Sp.s12),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  const SizedBox(height: Sp.s24),
                  if (!loading && places.isEmpty)
                    EmptyView(
                      title: 'No places saved',
                      subtitle:
                          'Add home, school, or any spot to get arrival alerts.',
                      actionLabel: 'Add place',
                      onAction: () => _showPlaceSheet(context),
                      icon: Icons.add_location_alt_rounded,
                    )
                  else
                    for (final p in places) ...[
                      HaloCard(
                        onTap: () => _showPlaceSheet(context, place: p),
                        child: Row(
                          children: [
                            IconTile(
                              icon: _placeIcon(p.iconKey),
                              colorKey: p.colorKey ?? 'primary',
                              size: 48,
                            ),
                            const SizedBox(width: Sp.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: text.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(
                                    p.address.isEmpty
                                        ? '${p.radiusMeters.round()} m radius'
                                        : p.address,
                                    style: text.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline_rounded,
                                  color: t.error),
                              onPressed: () {
                                context.read<GeofenceBloc>().add(
                                      GeofenceDeleteRequested(
                                        circleId: p.circleId,
                                        placeId: p.id,
                                      ),
                                    );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Sp.s12),
                    ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _PlaceSheet extends StatefulWidget {
  const _PlaceSheet({this.place, required this.circleId});
  final SavedPlaceEntity? place;
  final String circleId;

  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  late final TextEditingController _name;
  late final TextEditingController _address;
  late double _radius;
  var _arrive = true;
  var _leave = true;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.place?.name ?? '');
    _address = TextEditingController(text: widget.place?.address ?? '');
    _radius = widget.place?.radiusMeters ?? 150;
    _arrive = widget.place?.notifyOnArrive ?? true;
    _leave = widget.place?.notifyOnLeave ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a place name')),
      );
      return;
    }
    setState(() => _saving = true);
    GeoPointEntity location = widget.place?.location ??
        const GeoPointEntity(lat: 25.2048, lng: 55.2708);
    try {
      final locResult = await sl<LocationRepository>().getCurrentLocation();
      locResult.fold((_) {}, (loc) => location = loc);
    } catch (_) {}

    final place = SavedPlaceEntity(
      id: widget.place?.id ?? '',
      circleId: widget.circleId,
      name: name,
      address: _address.text.trim().isEmpty
          ? '${location.lat.toStringAsFixed(4)}, ${location.lng.toStringAsFixed(4)}'
          : _address.text.trim(),
      location: location,
      radiusMeters: _radius,
      iconKey: widget.place?.iconKey ?? 'home',
      colorKey: widget.place?.colorKey ?? 'teal',
      notifyOnArrive: _arrive,
      notifyOnLeave: _leave,
      createdAt: widget.place?.createdAt ?? DateTime.now(),
    );

    if (!mounted) return;
    context.read<GeofenceBloc>().add(GeofenceSaveRequested(place));
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _arrive || _leave
              ? 'Place saved — alerts are on'
              : 'Place saved',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.place == null ? 'Add place' : 'Edit ${widget.place!.name}',
              style: text.titleLarge,
            ),
            const SizedBox(height: Sp.s16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Place name',
                prefixIcon: Icon(Icons.edit_location_alt_rounded, size: 20),
              ),
            ),
            const SizedBox(height: Sp.s12),
            TextField(
              controller: _address,
              decoration: const InputDecoration(
                hintText: 'Address (optional)',
                prefixIcon: Icon(Icons.place_outlined, size: 20),
              ),
            ),
            const SizedBox(height: Sp.s16),
            ClipRRect(
              borderRadius: BorderRadius.circular(Rd.md),
              child: SizedBox(
                height: 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const MapPreview(),
                    Center(
                      child: Container(
                        width: 40 + _radius / 6,
                        height: 40 + _radius / 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.primary.withValues(alpha: .12),
                          border: Border.all(color: t.primary, width: 1.5),
                        ),
                      ),
                    ),
                    Center(
                      child: Icon(Icons.location_on_rounded,
                          color: t.primary, size: 28),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Sp.s12),
            Row(
              children: [
                Text('Radius', style: text.titleSmall),
                Expanded(
                  child: Slider(
                    value: _radius,
                    min: 50,
                    max: 500,
                    activeColor: t.primary,
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                ),
                Text(
                  '${_radius.round()} m',
                  style: text.bodyMedium!.copyWith(
                    fontFeatures: [const FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            SwitchListTile(
              value: _arrive,
              onChanged: (v) => setState(() => _arrive = v),
              contentPadding: EdgeInsets.zero,
              title: Text('Notify on arrival', style: text.bodyLarge),
            ),
            SwitchListTile(
              value: _leave,
              onChanged: (v) => setState(() => _leave = v),
              contentPadding: EdgeInsets.zero,
              title: Text('Notify on departure', style: text.bodyLarge),
            ),
            const SizedBox(height: Sp.s16),
            PrimaryButton(
              label: _saving ? 'Saving…' : 'Save place',
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
