import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spice_street/services/auth_service.dart';
import 'package:spice_street/screens/home_screen.dart';
import 'package:spice_street/screens/admin_orders_screen.dart';
import 'package:spice_street/screens/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isAdminChecked = false; // Controls the roles authorization logic gating

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    DocumentSnapshot? userDoc = await _authService.signInUser(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (userDoc != null && userDoc.exists) {
      String databaseRole = userDoc['role'] ?? 'customer';

      if (_isAdminChecked) {
        // Gated access control check for dashboard configurations
        if (databaseRole == 'admin') {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AdminOrdersScreen()));
        } else {
          _authService.signOut(); // Revoke session since checkpoint criteria failed
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Access Denied: Account is not authorized as Admin.")),
          );
        }
      } else {
        // Direct route to client interface operations flow configuration
        if (databaseRole == 'customer') {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
        } else {
          // If they are an admin but didn't check the box, redirect them to admin panels anyway
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AdminOrdersScreen()));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Failed: Invalid email or password entries.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      "Spice Street",
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                    const SizedBox(height: 40),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: "Email Address", border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? "Enter email" : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? "Enter password" : null,
                    ),
                    const SizedBox(height: 15),
                    CheckboxListTile(
                      title: const Text("Login as Dashboard Admin"),
                      value: _isAdminChecked,
                      activeColor: Colors.orange,
                      controlAffinity: ListTileControlAffinity.trailing,
                      onChanged: (bool? val) {
                        setState(() => _isAdminChecked = val!);
                      },
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        onPressed: _handleLogin,
                        child: const Text("Login", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => SignupScreen()));
                      },
                      child: const Text("Create a Customer Account", style: TextStyle(color: Colors.orange, fontSize: 16)),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}