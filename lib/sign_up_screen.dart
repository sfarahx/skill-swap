import 'package:flutter/material.dart';

import 'imports.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> signUp() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text;
    String phone = phoneController.text.trim();

    if (name.isEmpty) {
      showMessage('Please enter your name.');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      showMessage('Please enter a valid email.');
      return;
    }
    if (password.length < 6) {
      showMessage('The password must have at least 6 characters.');
      return;
    }

    // each email can be used by one account only
    bool taken = await DatabaseHelper().emailExists(email);
    if (!mounted) return;
    if (taken) {
      showMessage('This email is already registered.');
      return;
    }

    // save the new user in the database and log them in
    currentUser = await DatabaseHelper().registerUser(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainShell()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 440,

          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Create account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: mainText,
                  ),
                ),

                const SizedBox(height: 24),

                FieldLabel('Name', 'Your name', controller: nameController),

                FieldLabel(
                  'Email',
                  'you@email.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: emailController,
                ),

                FieldLabel(
                  'Password',
                  'Min. 6 characters',
                  obscure: true,
                  controller: passwordController,
                ),

                FieldLabel(
                  'Phone',
                  'Shown only after a swap is accepted',
                  keyboardType: TextInputType.phone,
                  controller: phoneController,
                ),

                ElevatedButton(onPressed: signUp, child: const Text('Sign up')),

                const SizedBox(height: 12),

                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Already have an account? Log in',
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
