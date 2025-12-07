import 'package:chud/page/registerpage.dart';
import 'package:chud/page/loginpage.dart';
import 'package:chud/page/homepage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _secureStorage = const FlutterSecureStorage();
  String _initialRoute = '/';

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    final token = await _secureStorage.read(key: 'auth_token');
    if (token != null) {
      final prefs = await SharedPreferences.getInstance();
      final userName = prefs.getString('user_name');
      final userEmail = prefs.getString('user_email');
      print('Loaded user: $userName ($userEmail)');
      
      setState(() {
        _initialRoute = '/homepage';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: _initialRoute,
      routes: {
        '/': (context) => Registerpage(),
        '/loginpage': (context) => Loginpage(),
        '/homepage': (context) => Homepage(),
      }
    );
  }
}