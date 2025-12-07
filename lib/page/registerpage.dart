import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Registerpage extends StatefulWidget {
  const Registerpage({super.key});

  @override
  State<Registerpage> createState() => _RegisterpageState();
}

class _RegisterpageState extends State<Registerpage> {
  TextEditingController nameC = TextEditingController();
  TextEditingController emailC = TextEditingController();
  TextEditingController passwordC = TextEditingController();

  String? name;
  String? email;
  String? password;
  String responseText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(width: 400,
                child: Column(
                  children: [
                    TextField(
                      controller: nameC,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        label: Text("Name"),
                      ),
                    )
                  ]
                ),
              ),
              SizedBox(height: 12),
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
                            Uri.parse("http://freeapi.tahuaci.com/api/register"),
                            body: {
                              'name': nameC.text,
                              'email': emailC.text,
                              'password': passwordC.text
                            },
                          );
                          Map<String, dynamic> data = jsonDecode(postresponse.body);
                          
                          if (postresponse.statusCode == 201 && data['status'] == 'success') {
                            // Navigate to login page on successful registration
                            if (mounted) {
                              Navigator.pushReplacementNamed(context, '/loginpage');
                            }
                          } else {
                            // Show error response
                            setState(() {
                              responseText = "Status Code: ${postresponse.statusCode}\n\nBody:\n${postresponse.body}";
                            });
                          }
                          
                          setState(() {
                            name = data['name'];
                            email = data['email'];
                            password = data['password'];
                          });
                          print(postresponse.statusCode);
                          print(postresponse.body);
                        },
                        child: Text("Kirim", style: TextStyle(color: Colors.white)),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 12),
              SizedBox(width: 400,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text("Sudah Punya Akun?"),
                    TextButton(onPressed: () {Navigator.pushNamed(context, '/loginpage');}, child: Text("Login")),
                  ],
                )
              )
            ]
          )
        ),
      )
    );
  }
}