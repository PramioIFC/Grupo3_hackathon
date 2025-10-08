import 'package:conecta_voz/main.dart';
import 'package:conecta_voz/screens/map_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(LoginPage());
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _controllerUser = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();

  @override
  void dispose() {
    _controllerUser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 200,
            width: 300,
            child: Center(
              child: Image.asset(
                'assets/Logo.png',
                width: 500,
                height: 200,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 300,
              child: TextField(
                cursorColor: darkBlue,

                controller: _controllerUser,
                decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: lightGray,
                  border: InputBorder.none,
                  labelStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                  floatingLabelStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                  label: Text("Usuário"),
                  focusColor: darkBlue,
                ),
              ),
            ),
          ),
          SizedBox(height: 30),
          Center(
            child: SizedBox(
              width: 300,
              child: TextField(
                controller: _controllerPassword,
                obscureText: true,
                decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: lightGray,
                  border: InputBorder.none,
                  labelStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                  floatingLabelStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                  label: Text("Senha"),
                  focusColor: darkBlue,
                ),
              ),
            ),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: lightBlue,
              padding: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: () {
              if (_controllerUser.text == "User" &&
                  _controllerPassword.text == "123") {
                dev = false;
                _controllerUser.text = "";
                _controllerPassword.text = "";
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const MapPage(),
                  ),
                );
              } else if (_controllerUser.text == "Dev" &&
                  _controllerPassword.text == "123") {
                dev = true;
                _controllerUser.text = "";
                _controllerPassword.text = "";
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const MapPage(),
                  ),
                );
              }
            },
            child: SizedBox(
              width: 260,
              child: Center(
                child: Text(
                  "Entrar",
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          Text("Não tem login? Cadastre-se"),
        ],
      ),
    );
  }
}
