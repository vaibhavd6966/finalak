import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:healthcare_app/DoctorSideUI.dart/HomeScreen.dart';
import 'package:healthcare_app/DoctorSideUI.dart/NavBar.dart';
import 'package:healthcare_app/OptionsPage.dart';
import 'package:healthcare_app/admin&user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DoctorsProfileScreen extends StatefulWidget {
  const DoctorsProfileScreen({super.key});

  @override
  _DoctorsProfileScreenState createState() => _DoctorsProfileScreenState();
}

class _DoctorsProfileScreenState extends State<DoctorsProfileScreen> {
  Future<Map<String, dynamic>> fetchProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? profileImageUrl = prefs.getString('profileImageUrl');
      final String? name = prefs.getString('name');
      final String? email = prefs.getString('email');
      final String? userId = prefs.getString('userId');
      final String? phone = prefs.getString('phone');
      final String? address = prefs.getString('address');

      return {
        'profileImageUrl': profileImageUrl ?? '',
        'name': name ?? 'Default Name',
        'email': email ?? 'default@example.com',
        'userId': userId ?? 'defaultUserId',
        'phone': phone ?? 'N/A',
        'address': address ?? 'N/A',
      };
    } catch (e) {
      throw Exception('Error fetching profile data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56.0), // Adjust the height if needed
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple, Colors.blue], // Define your gradient colors
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            title: const Text("Profile",
            style: TextStyle(
              color: Colors.white,
            ),
            
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent, // Make the AppBar background transparent
            elevation: 0, // Remove the shadow if you want a flat look
            leading: IconButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const NavBar()),
                );
              },
              icon: const Icon(Icons.arrow_back,
              color: Colors.white,
              ),
            ),
            
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchProfileData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final profileData = snapshot.data ?? {};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildProfileHeader(
                profileData['profileImageUrl'] ?? '',
                profileData['name'] ?? 'Default Name',
                profileData['email'] ?? 'default@example.com',
                profileData['userId'] ?? 'defaultUserId',
                profileData['phone'] ?? 'N/A',
                profileData['address'] ?? 'N/A',
              ),
              const SizedBox(height: 20),
              _buildProfileOption(context, 'Edit Profile', CreateProfilePage()),
              _buildProfileOption(context, 'Orders', null),
              _buildProfileOption(context, 'Settings', null),
              _buildProfileOption(context, 'Help Center', null),
              const Divider(),
              _buildLogoutOption(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(String profileImageUrl, String name, String email, String userId, String phone, String address) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundImage: profileImageUrl.isNotEmpty
              ? NetworkImage(profileImageUrl)
              : const AssetImage('assets/d3.jpg') as ImageProvider,
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(email, style: GoogleFonts.poppins(color: Colors.grey)),
        const SizedBox(height: 8),
        Text('Phone: $phone', style: GoogleFonts.poppins(fontSize: 14)),
        Text('Address: $address', style: GoogleFonts.poppins(fontSize: 14)),
      ],
    );
  }

  Widget _buildProfileOption(BuildContext context, String title, Widget? screen) {
    return ListTile(
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 16),
      ),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () {
        if (screen != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title is not available yet')),
          );
        }
      },
    );
  }

  Widget _buildLogoutOption(BuildContext context) {
    return ListTile(
      title: Text(
        'Logout',
        style: GoogleFonts.poppins(fontSize: 16, color: Colors.red),
      ),
      trailing: const Icon(Icons.logout, color: Colors.red),
      onTap: () {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Logout'),
              content: const Text('Are you sure you want to log out?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.clear();
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminUser()), // Replace with your login page
                    );
                  },
                  child: const Text('Logout'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// Placeholder for CreateProfilePage (replace with your implementation)
class CreateProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: const Center(child: Text('Profile Editing Page')),
    );
  }
}

// Placeholder for LoginPage (replace with your implementation)
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: const Center(child: Text('Login Page')),
    );
  }
}
