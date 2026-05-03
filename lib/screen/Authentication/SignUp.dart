import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:rpskindisease/mixin/responsive-layout-mixin.dart';
import 'package:rpskindisease/screen/Authentication/SignIn.dart';
import 'package:rpskindisease/widgets/AuthReusable/AuthReusable.dart';
import 'package:rpskindisease/widgets/Layout/InitialLayout.dart';
import 'package:rpskindisease/widgets/LoadingButton/loading_button.dart';

class SignUpScreen extends StatefulWidget with ResponsiveLayoutMixin {
  SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with ResponsiveLayoutMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;

  // Firebase Authentication instance
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    userNameController.dispose();
    mobileController.dispose();
    super.dispose();
  }

  void signUpUser(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return; // Prevent double-tap
    setState(() => _isLoading = true);

    try {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // Write user profile to Firestore (must succeed before we show success)
      try {
        await _firestore.collection('users').doc(uid).set({
          'userName': userNameController.text.trim(),
          'email': email,
          'mobile': mobileController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e, stackTrace) {
        debugPrint('Firestore write failed: $e');
        debugPrint('Stack: $stackTrace');
        rethrow;
      }

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Sign up successful!"),
      ));

      Get.off(() => SignInScreen());
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message ?? "An error occurred"),
      ));
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message ?? "Failed to save profile to Firestore"),
      ));
    } catch (e, stackTrace) {
      debugPrint('SignUp error: $e');
      debugPrint('Stack: $stackTrace');
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().length > 80 ? "An error occurred" : e.toString()),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InitialLayout(
      body: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create account',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your details to get started',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            SizedBox(
              height: getScreenHeight(context) * 0.03,
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: getScreenHeight(context) * 0.28,
                width: getScreenWidth(context),
                child: Image.asset(
                  'assets/images/login.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextFormField(
                      prefixIcon: Icons.person_outline_rounded,
                      obscure: false,
                      controller: userNameController,
                      labelText: 'Display name',
                      validator: (value) =>
                          value!.isEmpty ? "User Name can't be empty" : null,
                    ),
                    SizedBox(height: getScreenHeight(context) * 0.02),
                    CustomTextFormField(
                      prefixIcon: Icons.phone_iphone_rounded,
                      obscure: false,
                      controller: mobileController,
                      labelText: 'Mobile number',
                      textInputType: TextInputType.phone,
                      validator: (value) =>
                          value!.isEmpty ? " Mobile Number can't be empty" : null,
                    ),
                    SizedBox(height: getScreenHeight(context) * 0.02),
                    CustomTextFormField(
                      prefixIcon: Icons.email_outlined,
                      obscure: false,
                      controller: emailController,
                      labelText: 'Email address',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Email address can't be empty";
                        }
                        if (!_emailRegex.hasMatch(value.trim())) {
                          return "Please enter a valid email address";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: getScreenHeight(context) * 0.02),
                    CustomTextFormField(
                      prefixIcon: Icons.lock_outline_rounded,
                      obscure: true,
                      controller: passwordController,
                      labelText: 'Password',
                      validator: (value) =>
                          value!.isEmpty ? "Password can't be empty" : null,
                    ),
                    SizedBox(height: getScreenHeight(context) * 0.03),
                    LoadingButton(
                      isLoading: _isLoading,
                      onPressed: () => signUpUser(context),
                      label: 'Create account',
                    ),
                    SizedBox(
                      height: getScreenHeight(context) * 0.02,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Get.to(() => SignInScreen());
                          },
                          child: const Text('Sign in'),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}
