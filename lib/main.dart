import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red.shade900),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),
      home: const EmergencyContactsScreen(),
    );
  }
}

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  final List<Map<String, dynamic>> contacts = const [
    {
      'title': 'Campus Security',
      'icon': Icons.security,
      'phone': '+923001234567',
      'email': 'security@campus.edu.pk',
      'color': Colors.blue,
    },
    {
      'title': 'Medical Center',
      'icon': Icons.local_hospital,
      'phone': '+923219876543',
      'email': 'medical@campus.edu.pk',
      'color': Colors.green,
    },
    {
      'title': 'Fire & Rescue',
      'icon': Icons.local_fire_department,
      'phone': '1122',
      'email': 'fire@campus.edu.pk',
      'color': Colors.deepOrange,
    },
  ];

  void _showConfirmationDialog(BuildContext context, String actionType, String targetName, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text('Confirm $actionType'),
          content: Text('Do you want to $actionType $targetName?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchPhone(BuildContext context, String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (!await canLaunchUrl(phoneUri)) {
      _showError(context, 'Dialer app not found.');
      return;
    }
    try {
      await launchUrl(phoneUri);
    } catch (e) {
      _showError(context, 'Could not open dialer.');
    }
  }

  Future<void> _launchSMS(BuildContext context, String phone, String title) async {
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: {'body': 'EMERGENCY: I need help from $title immediately.'},
    );
    if (!await canLaunchUrl(smsUri)) {
      _showError(context, 'SMS app not found.');
      return;
    }
    try {
      await launchUrl(smsUri);
    } catch (e) {
      _showError(context, 'Could not open SMS composer.');
    }
  }

  Future<void> _launchEmail(BuildContext context, String email, String title) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'EMERGENCY ALERT: $title',
        'body': 'This is an emergency message from the campus app. Please respond immediately.',
      },
    );
    if (!await canLaunchUrl(emailUri)) {
      _showError(context, 'No email app found.');
      return;
    }
    try {
      await launchUrl(emailUri);
    } catch (e) {
      _showError(context, 'Could not open email app.');
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Campus Emergency Contacts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          final contact = contacts[index];
          return Card(
            elevation: 5,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact Header (Icon + Title)
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: contact['color'].withOpacity(0.2),
                        radius: 25,
                        child: Icon(contact['icon'], color: contact['color'], size: 30),
                      ),
                      const SizedBox(width: 15),
                      // Wrapped in Expanded to prevent long names from breaking layout
                      Expanded(
                        child: Text(
                          contact['title'],
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 30),
                  
                  // Details
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 18, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          contact['phone'], 
                          style: const TextStyle(fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.email, size: 18, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          contact['email'], 
                          style: const TextStyle(fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Action Buttons (Fixed & Responsive)
                  Row(
                    children: [
                      // Call Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showConfirmationDialog(
                            context, 'Call', contact['title'], 
                            () => _launchPhone(context, contact['phone'])
                          ),
                          icon: const Icon(Icons.call, size: 16), // Reduced Icon Size
                          label: const FittedBox(child: Text('Call')), // FittedBox ensures text fits
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue.shade800,
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4), // Adjusted padding
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      // SMS Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showConfirmationDialog(
                            context, 'Message', contact['title'], 
                            () => _launchSMS(context, contact['phone'], contact['title'])
                          ),
                          icon: const Icon(Icons.message, size: 16),
                          label: const FittedBox(child: Text('SMS')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange.shade800,
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      // Email Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showConfirmationDialog(
                            context, 'Email', contact['title'], 
                            () => _launchEmail(context, contact['email'], contact['title'])
                          ),
                          icon: const Icon(Icons.email, size: 16),
                          label: const FittedBox(child: Text('Email')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade800,
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}