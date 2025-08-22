import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ComplaintPage extends StatefulWidget {
  final String username;
  const ComplaintPage({super.key, required this.username});

  @override
  State<ComplaintPage> createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  final TextEditingController _complaintController = TextEditingController();
  bool _isLoading = false;
  String _message = '';

  Future<void> _submitComplaint() async {
    if (_complaintController.text.isEmpty) {
      setState(() {
        _message = "Please enter your complaint";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    final response = await http.post(
      Uri.parse("https://erp.jaygurudevfarshanmart.in/add_complaint.php"),
      body: {
        "username": widget.username,
        "complaint": _complaintController.text,
      },
    );

    setState(() {
      _isLoading = false;
      if (response.statusCode == 200) {
        _message = "Complaint submitted successfully!";
        _complaintController.clear();
      } else {
        _message = "Error submitting complaint";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Complaint")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _complaintController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Enter your complaint",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _submitComplaint,
                    icon: const Icon(Icons.send),
                    label: const Text("Submit"),
                  ),
            const SizedBox(height: 10),
            Text(
              _message,
              style: const TextStyle(color: Colors.red),
            )
          ],
        ),
      ),
    );
  }
}
