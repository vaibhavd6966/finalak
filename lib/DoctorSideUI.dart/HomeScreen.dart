import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:healthcare_app/DoctorSideUI.dart/SceduledAppoinment.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Appoinment.dart';
import 'PatientScreen.dart';
import 'package:healthcare_app/DoctorSideUI.dart/QuickStatCard.dart';
import 'package:healthcare_app/DoctorSideUI.dart/Review.Screen.dart';

class DoctorsHomeScreen extends StatefulWidget {
  const DoctorsHomeScreen({super.key});

  @override
  State<DoctorsHomeScreen> createState() => _DoctorsHomeScreenState();
}

class _DoctorsHomeScreenState extends State<DoctorsHomeScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> acceptAppointment(String appointmentId, Map<String, dynamic> appointmentData) async {
    try {
      // Add appointment to "scheduled" in Firestore
      await _firestore.collection('scheduled').doc(appointmentId).set(appointmentData);

      // Remove appointment from "bookings"
      await _firestore.collection('bookings').doc(appointmentId).delete();
    } catch (e) {
      print("Error accepting appointment: $e");
    }
  }

  Future<void> _storeName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('name', name);
  }

  Future<String?> _getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('name');
  }

  void showAcceptConfirmationDialog(
      BuildContext context, String appointmentId, Map<String, dynamic> appointmentData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Appointment"),
          content: const Text("Do you want to accept this appointment?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); 
              },
              child: const Text("Cancel"),
            ),
            Container(
              child: ElevatedButton(

                onPressed: () {
                  acceptAppointment(appointmentId, appointmentData).then((_) {
                    Navigator.of(context).pop(); // Close the dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Appointment accepted successfully!")),
                    );
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,                
                ),
                child: const Text("Accept"),

              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FutureBuilder<String?>(
                future: _getName(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text("Error: ${snapshot.error}");
                  } else if (snapshot.hasData) {
                    return Text(
                      "Hello, ${snapshot.data} 👋",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    );
                  } else {
                    return const Text("Hello! 👋", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                  }
                },
              ),
              const SizedBox(height: 8),
              Text(
                "Here's your dashboard for today:",
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  QuickStatCard(
                    title: "Patients",
                    value: "100+",
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => BookedPatientsScreen()),
                      );
                    },
                  ),
                  QuickStatCard(
                    title: "Scheduled",
                    value: "8",
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ScheduledAppointmentsScreen()),
                      );
                    },
                  ),
                  QuickStatCard(
                    title: "Reviews",
                    value: "5",
                    color: Colors.purple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ReviewsScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                "Upcoming Appointments",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                      return const Center(child: Text("No upcoming appointments."));
                    }

                    final appointments = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: appointments.length,
                      itemBuilder: (context, index) {
                        final appointment = appointments[index];
                        final data = appointment.data() as Map<String, dynamic>;
                        final id = appointment.id;

                        return AppointmentCard(
                          index: index + 1,
                          patientName: data['patientName'] ?? "Unknown",
                          time: data['time'] ?? "N/A",
                          phone: data['patientPhone'] ?? "N/A",
                          onAccept: () {
                            showAcceptConfirmationDialog(context, id, data);
                          },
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

class AppointmentCard extends StatelessWidget {
  final int index;
  final String patientName;
  final String time;
  final String phone;
  final VoidCallback onAccept;

  const AppointmentCard({
    super.key,
    required this.index,
    required this.patientName,
    required this.time,
    required this.phone,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
   return Card(
  margin: const EdgeInsets.symmetric(vertical: 8.0),
  elevation: 3,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  child: ListTile(
    leading: CircleAvatar(
      backgroundColor: Colors.blue,
      child: Text(
        index.toString(),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    ),
    title: Text(
      patientName,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Time: $time"),
        Text("Phone: $phone"),
      ],
    ),
    trailing: GestureDetector(
      onTap: onAccept,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          "Accept",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    ),
  ),
);

  }
}