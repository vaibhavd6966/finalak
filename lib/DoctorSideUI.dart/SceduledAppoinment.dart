import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:healthcare_app/DoctorSideUI.dart/HomeScreen.dart';
import 'package:healthcare_app/DoctorSideUI.dart/NavBar.dart';
import 'package:healthcare_app/DoctorSideUI.dart/VedioCall.dart';
import 'package:healthcare_app/homescreen.dart';

class ScheduledAppointmentsScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

 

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
            title: const Text("Scheduled Appoinments",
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
                "Your Scheduled Appointments",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('scheduled').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No scheduled appointments yet."));
                    }

                    final appointments = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: appointments.length,
                      itemBuilder: (context, index) {
                        final data = appointments[index].data() as Map<String, dynamic>;
                        return ScheduledAppointmentCard(
                          index: index + 1,
                          patientName: data['patientName'] ?? "Unknown",
                          time: data['time'] ?? "N/A",
                          date: data['date'] ?? "N/A",
                          phone: data['patientPhone'] ?? "N/A",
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

class ScheduledAppointmentCard extends StatelessWidget {
  final int index;
  final String patientName;
  final String time;
  final String date;
  final String phone;

  const ScheduledAppointmentCard({
    super.key,
    required this.index,
    required this.patientName,
    required this.time,
    required this.date,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.blue,
              child: Text(
                index.toString(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patientName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text("Time: $time"),
                  Text("Date: $date"),
                  Text("Phone: $phone"),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.phone, color: Colors.purple),
              onPressed: () {
                Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const Vediocall()
                        ),
                      );
              },
            ),
          ],
        ),
      ),
    );
  }
}
