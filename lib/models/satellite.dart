class SatelliteModel {
  final String id;
  final String name;
  final String noradId;
  final String tleLine1;
  final String tleLine2;
  final String? description;

  SatelliteModel({
    required this.id,
    required this.name,
    required this.noradId,
    required this.tleLine1,
    required this.tleLine2,
    this.description,
  });
}
