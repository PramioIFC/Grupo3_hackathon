class Complaint {
  String title;
  String description;
  double lat;
  double lon;

  Complaint({
    required this.title,
    required this.description,
    required this.lat,
    required this.lon,
  });

  Map<String, Object?> toMap() {
    return {'title': title, 'description': description, 'lat': lat, 'lon': lon};
  }

  @override
  String toString() {
    return 'Compaint{title: $title, description: $description, lat: $lat, lon: $lon}';
  }
}
