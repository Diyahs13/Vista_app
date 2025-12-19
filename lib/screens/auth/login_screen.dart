import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../driver/driver_dashboard.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await Provider.of<AuthProvider>(context, listen: false).login('driver@vista.com', 'password');
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const DriverDashboard()),
            );
          },
          child: const Text('Simulate Driver Login'),
        ),
      ),
    );
  }
}
