import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vista_app/providers/auth_provider.dart';
import 'package:vista_app/providers/request_provider.dart';
import 'package:vista_app/screens/auth/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use MultiProvider to provide multiple objects to the widget tree
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => AuthProvider()),
        ChangeNotifierProvider(create: (ctx) => RequestProvider()),
      ],
      child: MaterialApp(
        title: 'Vista App',
        theme: ThemeData(
          primarySwatch: Colors.teal,
          scaffoldBackgroundColor: const Color(0xFFF0F2F5),
          useMaterial3: true,
        ),
        home: const LoginScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
