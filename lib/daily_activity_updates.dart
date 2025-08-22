import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DailyActivityUpdatesPage extends StatefulWidget {
  const DailyActivityUpdatesPage({super.key});

  @override
  State<DailyActivityUpdatesPage> createState() => _DailyActivityUpdatesPageState();
}

class _DailyActivityUpdatesPageState extends State<DailyActivityUpdatesPage> {
  List<dynamic> updates = [];
  bool isLoading = true;

  Future<void> fetchUpdates() async {
    try {
      final response = await http.get(
        Uri.parse('https://erp.jaygurudevfarshanmart.in/get_updates.php'),
      );

      if (response.statusCode == 200) {
        setState(() {
          updates = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load updates');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to fetch updates')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUpdates();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),
      appBar: AppBar(
        title: const Text("Daily Activity Updates"),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : updates.isEmpty
              ? const Center(child: Text("No updates available."))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: updates.length,
                  itemBuilder: (context, index) {
                    final update = updates[index];
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              update['title'] ?? '',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (update['description'] != null && update['description'].toString().isNotEmpty)
                              Text(
                                update['description'],
                                style: const TextStyle(fontSize: 14, color: Colors.black87),
                              ),
                            const Divider(height: 20),
                            _buildInfoRow('Client', update['client_name']),
                            _buildInfoRow('Phone', update['phone_no']),
                            _buildInfoRow('Address', update['address']),
                            _buildInfoRow('Garden Type', update['garden_type']),
                            _buildInfoRow('Area', update['area']),
                            _buildInfoRow('Soil Test', update['soil_test'] == "1" ? "Yes" : "No"),
                            _buildInfoRow('Water Test', update['water_test'] == "1" ? "Yes" : "No"),
                            _buildInfoRow('Irrigation System', update['irrigation_system']),
                            _buildInfoRow('Management', update['management']),
                            _buildInfoRow('Implementation', update['implementation']),
                            _buildInfoRow('Timeline', update['timeline']),
                            _buildInfoRow('Via WhatsApp', update['contact_via_whatsapp'] == "1" ? "Yes" : "No"),
                            _buildInfoRow('Via Phone', update['contact_via_phone'] == "1" ? "Yes" : "No"),
                            _buildInfoRow('Date', update['created_at']),
                            const SizedBox(height: 10),
                            if (update['media_path'] != null && update['media_path'].isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  "https://erp.jaygurudevfarshanmart.in/uploads/${update['media_path']}",
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Text("Image not found"),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildInfoRow(String label, dynamic value) {
    if (value == null || value.toString().isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 130,
              child: Text(
                "$label:",
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              )),
          Expanded(
            child: Text(
              value.toString(),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
