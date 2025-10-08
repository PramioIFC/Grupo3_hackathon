import 'dart:ffi';

import 'package:latlong2/latlong.dart';

class Complaint {
  String title;
  String description;
  String position;

  Complaint({
    required this.title,
    required this.description,
    required this.position,
  });

  Map<String, Object?> toMap() {
    return {'title': title, 'description': description, 'position': position};
  }

  @override
  String toString() {
    return 'Compaint{title: $title, description: $description, position: $position}';
  }
}
