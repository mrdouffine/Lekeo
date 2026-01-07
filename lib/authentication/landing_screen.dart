import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/authentication_provider.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  @override
  void initState() {
    super.initState();
    // Utilisation de WidgetsBinding pour s'assurer que l'appel se fait dans le bon contexte
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAuthentification();
    });
  }

  Future<void> checkAuthentification() async {
    final authProvider = context.read<AuthenticationProvider>();
    bool isAuthenticated = await authProvider.checkAuthenticationState();
    navigate(isAuthenticated: isAuthenticated);
  }

  void navigate({required bool isAuthenticated}) {
    if (isAuthenticated) {
      Navigator.pushReplacementNamed(context, Constants.homeScreen);
    } else {
      Navigator.pushReplacementNamed(context, Constants.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          height: 350,
          width: 200,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/chatting.png',
                height: 200, // Ajustez la taille si nécessaire
                width: 200,  // Ajustez la taille si nécessaire
              ),
              const SizedBox(height: 20),
              const LinearProgressIndicator(), // Remplacez par CircularProgressIndicator
            ],
          ),
        ),
      ),
    );
  }
}