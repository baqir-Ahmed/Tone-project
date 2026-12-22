import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'constant.dart';
import 'home.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true;
  bool isLoading = false;

  String errorMessage = '';

  final _auth = FirebaseAuth.instance;

  TextEditingController usernameController =
      TextEditingController();

  TextEditingController emailController =
      TextEditingController();

  TextEditingController passwordController =
      TextEditingController();


  // Authentication

  Future<void> authenticate() async {

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {

      if (isLogin) {

        await _auth.signInWithEmailAndPassword(
          email: emailController.text,
          password: passwordController.text,
        );

      } else {

        final newUser =
            await _auth.createUserWithEmailAndPassword(
          email: emailController.text,
          password: passwordController.text,
        );

        await newUser.user!.updateDisplayName(
          usernameController.text,
        );
      }

      passwordController.clear();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(),
          ),
        );
      }

    } on FirebaseAuthException catch (e) {

      print(e.code);

      if (mounted) {
        setState(() {
          errorMessage = e.message ?? e.code;
        });
      }

    } catch (e) {

      print(e);

      if (mounted) {
        setState(() {
          errorMessage = 'An unexpected error occurred.';
        });
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(24),
          children: [

            SizedBox(height: 60),

            Center(
              child: Icon(
                Icons.graphic_eq,
                color: kPrimaryColor,
                size: 65,
              ),
            ),

            SizedBox(height: 12),

            Center(
              child: Text(
                'tone.',
                style: TextStyle(
                  color: kPrimaryColor,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 12),

            Text(
              'Discover. Rate. Review.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kSecondaryTextColor,
                fontSize: 16,
              ),
            ),

            SizedBox(height: 40),

            Text(
              isLogin
                  ? 'Welcome back.'
                  : 'Create account.',
              style: TextStyle(
                color: kPrimaryTextColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 24),

            if (!isLogin)
              AuthField(
                hint: 'Username',
                fieldIcon: Icons.person_outline,
                controller: usernameController,
              ),

            AuthField(
              hint: 'Email',
              fieldIcon: Icons.email_outlined,
              controller: emailController,
            ),

            AuthField(
              hint: 'Password',
              fieldIcon: Icons.lock_outline,
              controller: passwordController,
            ),

            if (errorMessage != '')
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14,
                ),
              ),

            SizedBox(height: 16),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  if (!isLoading) {
                    authenticate();
                  }
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),

                child: Text(
                  isLoading
                      ? 'Please wait...'
                      : isLogin
                          ? 'Sign In'
                          : 'Create Account',
                  style: TextStyle(
                    color: kBackgroundColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: 16),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [

                Text(
                  isLogin
                      ? "Don't have an account?"
                      : 'Already have an account?',
                  style: TextStyle(
                    color: kSecondaryTextColor,
                  ),
                ),

                TextButton(
                  onPressed: () {
                    if (!isLoading) {
                      setState(() {
                        isLogin = !isLogin;
                        errorMessage = '';
                      });
                    }
                  },

                  child: Text(
                    isLogin ? 'Sign Up' : 'Sign In',
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}


// Reusable TextField

class AuthField extends StatelessWidget {

  final String hint;
  final IconData fieldIcon;
  final TextEditingController controller;

  AuthField({
    required this.hint,
    required this.fieldIcon,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [

          Icon(
            fieldIcon,
            color: kPrimaryColor,
          ),

          SizedBox(width: 12),

          Expanded(
            child: TextField(
              controller: controller,

              obscureText: hint == 'Password',

              style: TextStyle(
                color: kPrimaryTextColor,
              ),

              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: kSecondaryTextColor,
                ),
                filled: true,
                fillColor: kSurfaceColor,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}