import 'package:conecta_voz/screens/login_page.dart';
import 'package:flutter/material.dart';

Color darkBlue = Color.fromARGB(255, 26, 44, 99);
Color lightBlue = Color.fromARGB(255, 96, 141, 189);
Color gray = Color.fromARGB(255, 65, 73, 85);
Color lightGray = Color.fromARGB(255, 208, 208, 208);
Color background = Color.fromARGB(255, 232, 232, 232);
bool dev = true;

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        scaffoldBackgroundColor: background,

        textSelectionTheme: TextSelectionThemeData(
          cursorColor: darkBlue,
          selectionColor: darkBlue.withOpacity(0.4),
          selectionHandleColor: darkBlue,
        ),
      ),
      title: 'Conecta Voz',

      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
