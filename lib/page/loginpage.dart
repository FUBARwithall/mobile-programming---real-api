import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  final _secureStorage = const FlutterSecureStorage();

  TextEditingController emailC = TextEditingController();
  TextEditingController passwordC = TextEditingController();

  String? email;
  String? password;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(width: 400,
                child: Column(
                  children: [
                    TextField(
                      controller: emailC,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        label: Text("Email"),
                      ),
                    ),
                  ]
                ),
              ),
              SizedBox(height: 12),
              SizedBox(width: 400,
                child: Column(
                  children: [     
                    TextField(
                      controller: passwordC,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        label: Text("Password"),
                      ),
                    ),
                  ]
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: 400,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: () async {
                          var postresponse = await http.post(
                            Uri.parse("http://freeapi.tahuaci.com/api/login"),
                            body: {
                              'email': emailC.text,
                              'password': passwordC.text
                            },
                          );

                          Map<String, dynamic> data = {};
                          try {
                            data = jsonDecode(postresponse.body);
                          } catch (e) {
                            // ignore json parse errors
                          }

                          if (postresponse.statusCode == 200 && data['status'] == 'success') {
                            // Save token to secure storage
                            final token = data['data']?['token'] as String?;
                            if (token != null) {
                              await _secureStorage.write(key: 'auth_token', value: token);
                            }
                            
                            // Save user data to shared_preferences
                            final user = data['data']?['user'];
                            if (user != null) {
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setInt('user_id', user['id'] ?? 0);
                              await prefs.setString('user_name', user['name'] ?? '');
                              await prefs.setString('user_email', user['email'] ?? '');
                            }
                            
                            // navigate to /homepage on successful login and pass the response body
                            if (mounted) {
                              Navigator.pushReplacementNamed(context, '/homepage', arguments: postresponse.body);
                            }
                          } else {
                            // show a brief error to the user
                            String msg = data['message'] ?? 'Login failed';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$msg (code: ${postresponse.statusCode})')),
                            );
                          }
                        },
                        child: Text("Login", style: TextStyle(color: Colors.white)),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 12),
            ]
          )
        ),
      )
    );
  }
}
