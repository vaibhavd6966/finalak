import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:healthcare_app/DoctorSideUI.dart/HomeScreen.dart';
import 'package:healthcare_app/DoctorSideUI.dart/NavBar.dart';

class BookedPatientsScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

   BookedPatientsScreen({super.key});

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
            title: const Text("Patients",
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "List of Patients",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('bookings').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No Patients found."));
                    }

                    final bookings = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final data = bookings[index].data() as Map<String, dynamic>;
                        return PatientCard(
                          patientName: data['patientName'] ?? "Unknown",
                          appointmentTime: data['time'] ?? "N/A",
                          date: data['date'] ?? "N/A",
                          phone: data['patientPhone'] ?? "N/A",
                          reason: data['reason'] ?? "No reason provided",
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PatientCard extends StatelessWidget {
  final String patientName;
  final String appointmentTime;
  final String date;
  final String phone;
  final String reason;

  const PatientCard({
    super.key,
    required this.patientName,
    required this.appointmentTime,
    required this.date,
    required this.phone,
    required this.reason,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
           const  CircleAvatar(
              radius: 34,
              backgroundColor: Colors.blue,
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patientName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("Appointment Time: $appointmentTime"),
                  Text("Date: $date"),
                  Text("Phone: $phone"),
                  const SizedBox(height: 8),
                  Text(
                    "Reason: $reason",
                    style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
