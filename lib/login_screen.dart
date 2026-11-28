import 'package:flutter/material.dart';

import 'imports.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> login() async {
    String email = emailController.text.trim();
    String password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Please enter your email and password.');
      return;
    }

    // look for the user in the database
    AppUser? user = await DatabaseHelper().login(email, password);

    if (!mounted) return;

    if (user == null) {
      showMessage('Wrong email or password.');
      return;
    }

    // remember who is logged in
    currentUser = user;

    // open the main screen and remove Login from the stack
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainShell()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 440,

          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // logo
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.swap_horiz_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Skill Swap',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: mainText,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Trade skills, not money',
                  style: TextStyle(fontSize: fsTitle, color: mutedText),
                ),

                const SizedBox(height: 28),

                FieldLabel(
                  'Email',
                  'you@email.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: emailController,
                ),

                FieldLabel(
                  'Password',
                  '••••••••',
                  obscure: true,
                  controller: passwordController,
                ),

                ElevatedButton(onPressed: login, child: const Text('Log in')),

                const SizedBox(height: 12),

                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignUpScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'No account? Sign up',
                    style: TextStyle(
                      fontSize: fsBody,
                      fontWeight: FontWeight.w600,
                      color: mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
