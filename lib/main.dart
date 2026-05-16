import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Your Providers - FIXED IMPORT PATHS
import 'package:spice_street/providers/food_provider.dart';

// Your Screens - FIXED IMPORT PATHS
import 'package:spice_street/screens/splash_screen.dart';
import 'package:spice_street/screens/location_screen.dart';
import 'package:spice_street/screens/home_screen.dart';
import 'package:spice_street/screens/login_screen.dart';
import 'package:spice_street/screens/food_detail_screen.dart';
import 'package:spice_street/screens/cart_screen.dart';
import 'package:spice_street/screens/admin_orders_screen.dart';

// Global Connectivity Wrapper - FIXED IMPORT PATH
import 'package:spice_street/widgets/connectivity_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Looks for your google-services.json file in android/app
    await Firebase.initializeApp();
    print("Firebase connected successfully!");
  } catch (e) {
    print("Firebase initialization error: $e");
  }
  
  runApp(SpiceStreetApp());
}

class SpiceStreetApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Provides the Food/Cart data to every screen in the app
      providers: [
        ChangeNotifierProvider(
          create: (_) => FoodProvider()..getFoods()..fetchBestSelling(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Spice Street',
        
        // App Theme Configuration
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.orange,
            primary: Colors.orange,
            secondary: Colors.deepOrangeAccent,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
          ),
        ),

        // Wrap the entire app with the Connectivity Wrapper to instantly detect internet drops
        builder: (context, child) {
          return ConnectivityWrapper(child: child!);
        },

        // Clean Authentication State Hub
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, authSnapshot) {
            // While evaluating login status, show a clean loading indicator
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator(color: Colors.orange)),
              );
            }

            // If user data exists, evaluate their dashboard access role mapping
            if (authSnapshot.hasData && authSnapshot.data != null) {
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(authSnapshot.data!.uid)
                    .get(),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator(color: Colors.orange)),
                    );
                  }

                  if (userSnapshot.hasData && userSnapshot.data!.exists) {
                    String role = userSnapshot.data!['role'] ?? 'customer';
                    
                    // Route to correct panel matching role string exactly
                    if (role == 'admin') {
                      return AdminOrdersScreen();
                    }
                  }
                  
                  // Default fallback for regular customers
                  return HomeScreen();
                },
              );
            }

            // No active session found? Send straight to the Login portal
            return LoginScreen();
          },
        ),

        // Named Route Setup for standard customer workflows
        routes: {
          '/location': (context) => LocationScreen(),
          '/home': (context) => HomeScreen(),
          '/detail': (context) => FoodDetailScreen(),
          '/cart': (context) => CartScreen(),
          '/login': (context) => LoginScreen(),
        },
      ),
    );
  }
}