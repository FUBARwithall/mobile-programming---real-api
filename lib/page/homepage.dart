import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    // Read response JSON from route arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    final responseJson = (args is String) ? args : null;

    Map<String, dynamic> parsed = {};
    String? errorMessage;
    
    if (responseJson == null) {
      errorMessage = 'No response data provided';
    } else {
      try {
        parsed = jsonDecode(responseJson) as Map<String, dynamic>;
      } catch (e) {
        errorMessage = 'Failed to parse response: ${e.toString()}';
      }
    }
    final user = parsed['data']?['user'] ?? {};
    final token = parsed['data']?['token'] ?? '';

    final labelStyle = TextStyle(fontWeight: FontWeight.w600);
    final valueStyle = TextStyle();

    Widget tableRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 130, child: Text(label, style: labelStyle)),
            Expanded(child: Text(value, style: valueStyle)),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: errorMessage != null
                  ? Column(
                      children: [
                        Icon(Icons.error, size: 64, color: Colors.red),
                        SizedBox(height: 16),
                        Text(
                          'Error',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text('Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(parsed['status']?.toString() ?? ''),
                  SizedBox(height: 12),

                  Text('Message', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(parsed['message']?.toString() ?? ''),
                  SizedBox(height: 16),

                  Text('User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          tableRow('ID', user['id']?.toString() ?? ''),
                          tableRow('Name', user['name']?.toString() ?? ''),
                          tableRow('Email', user['email']?.toString() ?? ''),
                          tableRow('Email Verified At', user['email_verified_at']?.toString() ?? 'null'),
                          tableRow('Created At', user['created_at']?.toString() ?? ''),
                          tableRow('Updated At', user['updated_at']?.toString() ?? ''),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 16),
                  Text('Token', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableText(token, style: const TextStyle(fontFamily: 'monospace')),
                        ),
                        IconButton(
                          tooltip: 'Copy token',
                          icon: const Icon(Icons.copy),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: token));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Token copied to clipboard')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
