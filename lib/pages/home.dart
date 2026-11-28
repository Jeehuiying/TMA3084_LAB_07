import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],

      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {

          return Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(25),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    // Logo
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade100,
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white,
                        backgroundImage: const AssetImage(
                          'assets/images/logo.jpg',
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Welcome title
                    Text(
                      "Welcome to House Cleaning Application",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Subtitle
                    Text(
                      "A cleaner home, a happier life!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.pink[400],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Create Account Button
                    _button(
                      context,
                      "Create Account",
                      Icons.person_add,
                      '/signup',
                      Colors.pink.shade300,
                    ),

                    const SizedBox(height: 15),

                    // Login Button
                    _button(
                      context,
                      "Login",
                      Icons.login,
                      '/login',
                      Colors.green.shade700,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --------------------- REUSABLE BUTTON ---------------------

  Widget _button(
      BuildContext context,
      String text,
      IconData icon,
      String route,
      Color buttonColor,
      ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon: Icon(icon),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
      ),
    );
  }
}
