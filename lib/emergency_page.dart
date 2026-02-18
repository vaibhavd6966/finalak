import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

class SOSPage extends StatefulWidget {
  const SOSPage({super.key});

  @override
  State<SOSPage> createState() => _SOSPageState();
}

class _SOSPageState extends State<SOSPage> {
  final TextEditingController numberController = TextEditingController();
  List<String> contacts = [];
  final AudioPlayer player = AudioPlayer();
  bool isSending = false;

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  @override
  void dispose() {
    numberController.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> saveContacts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('contacts', contacts);
  }

  Future<void> loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      contacts = prefs.getStringList('contacts') ?? [];
    });
  }

  void addContact() {
    String number = numberController.text.trim();

    if (number.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(number)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid 10 digit number")),
      );
      return;
    }

    if (contacts.contains(number)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Number already added")),
      );
      return;
    }

    setState(() {
      contacts.add(number);
      numberController.clear();
    });

    saveContacts();
  }

  void deleteContact(int index) {
    setState(() {
      contacts.removeAt(index);
    });
    saveContacts();
  }

  Future<void> playSiren() async {
    await player.stop();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setSource(AssetSource('siren.mp3'));
    await player.resume();
  }

  Future<void> stopSiren() async {
    await player.stop();
  }

  Future<void> sendSOS() async {
    if (contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add at least one emergency contact")),
      );
      return;
    }

    setState(() => isSending = true);

    await playSiren();

    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location permission denied")),
      );
      setState(() => isSending = false);
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enable location from settings")),
      );
      await Geolocator.openAppSettings();
      setState(() => isSending = false);
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    String mapLink =
        "https://www.google.com/maps?q=${position.latitude},${position.longitude}";

    String message = "🚨 SOS! I need help.\nMy Location:\n$mapLink";

    for (String number in contacts) {
      final Uri smsUri = Uri(
        scheme: 'sms',
        path: number,
        queryParameters: {'body': message},
      );

      await launchUrl(
        smsUri,
        mode: LaunchMode.externalApplication,
      );
    }

    setState(() => isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      appBar: AppBar(
        title: const Text("Emergency SOS"),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Contact Input Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: numberController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: "Enter 10 digit number",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: addContact,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text("Add"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Contact List
            Expanded(
              child: contacts.isEmpty
                  ? const Center(
                      child: Text(
                        "No emergency contacts added",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.phone, color: Colors.red),
                            title: Text(contacts[index]),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteContact(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 20),

            // SOS Button
            ElevatedButton(
              onPressed: isSending ? null : sendSOS,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding:
                    const EdgeInsets.symmetric(horizontal: 80, vertical: 25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                elevation: 8,
              ),
              child: isSending
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      "SEND SOS",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),

            const SizedBox(height: 15),

            // Stop Button
            ElevatedButton(
              onPressed: stopSiren,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
              ),
              child: const Text("STOP SIREN"),
            )
          ],
        ),
      ),
    );
  }
}
