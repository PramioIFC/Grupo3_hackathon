import 'dart:typed_data';

class Complaint {
  String title;
  String description;
  double lat;
  double lon;
  int status;
  int likes;
  final Uint8List? image;

  Complaint({
    required this.title,
    required this.description,
    required this.lat,
    required this.lon,
    required this.status,
    required this.likes,
    this.image,
  });

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'description': description,
      'lat': lat,
      'lon': lon,
      'status': status,
      'likes': likes,
      'image': image,
    };
  }

  @override
  String toString() {
    return 'Compaint{title: $title, description: $description, lat: $lat, lon: $lon}';
  }

  factory Complaint.fromMap(Map<dynamic, dynamic> map) {
    return Complaint(
      title: map['title'],
      description: map['description'],
      lat: map['lat'],
      lon: map['lon'],
      likes: map['likes'],
      status: map['status'],
      image: map['image'],
    );
  }
}
