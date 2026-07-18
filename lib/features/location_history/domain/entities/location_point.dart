import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';

class LocationPoint extends Equatable {
  const LocationPoint({
    required this.id,
    required this.location,
    this.place,
  });

  final String id;
  final GeoPointEntity location;
  final String? place;

  @override
  List<Object?> get props => [id, location, place];
}
