import 'package:conecta_voz/screens/login_page.dart';
import 'package:flutter/material.dart';

Color darkBlue = Color.fromARGB(255, 26, 44, 99);
Color lightBlue = Color.fromARGB(255, 96, 141, 189);
Color gray = Color.fromARGB(255, 65, 73, 85);
Color lightGray = Color.fromARGB(255, 208, 208, 208);
Color background = Color.fromARGB(255, 232, 232, 232);
bool dev = true;

class Complaint {
  String title;
  String description;
  double lat;
  double lon;
  int status;
  int likes;

  Complaint({
    required this.title,
    required this.description,
    required this.lat,
    required this.lon,
    required this.status,
    required this.likes,
  });
}

List<Complaint> complaints = [
  Complaint(
    title: "Teste",
    description: "Descroção",
    lat: -27,
    lon: 52,
    likes: 12,
    status: 1,
  ),
];

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Conecta Voz',
      theme: ThemeData(scaffoldBackgroundColor: background),
      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
