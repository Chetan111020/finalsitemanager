import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DailyAttendanceAddPage extends StatefulWidget {
  final String username;

  const DailyAttendanceAddPage({super.key, required this.username});

  @override
  State<DailyAttendanceAddPage> createState() => _DailyAttendanceAddPageState();
}

class _DailyAttendanceAddPageState extends State<DailyAttendanceAddPage> {
  final _formKey = GlobalKey<FormState>();

  String? siteName;
  String? status;
  int majoorCount = 0;
  List<String> majoorNames = [];
  DateTime? selectedDate;

  final List<String> siteOptions = ["REAL BUNGLOW", "SITE 2", "SITE 3"];
  final List<String> statusOptions = ["Present", "Absent", "Half Day"];

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Attendance")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Site Name dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Site Name"),
                items: siteOptions
                    .map((site) =>
                        DropdownMenuItem(value: site, child: Text(site)))
                    .toList(),
                value: siteName,
                onChanged: (value) => setState(() => siteName = value),
                validator: (value) =>
                    value == null ? "Please select site" : null,
              ),
              const SizedBox(height: 12),

              // User Name - Read only
              TextFormField(
                initialValue: widget.username,
                decoration: const InputDecoration(labelText: "User Name"),
                readOnly: true,
              ),
              const SizedBox(height: 12),

              // Status dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Status"),
                items: statusOptions
                    .map((st) =>
                        DropdownMenuItem(value: st, child: Text(st)))
                    .toList(),
                value: status,
                onChanged: (value) => setState(() => status = value),
                validator: (value) =>
                    value == null ? "Please select status" : null,
              ),
              const SizedBox(height: 12),

              // Majoor Count
              TextFormField(
                decoration: const InputDecoration(labelText: "Majoor Count"),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  int count = int.tryParse(value) ?? 0;
                  setState(() {
                    majoorCount = count;
                    majoorNames =
                        List.generate(count, (index) => ""); // Empty list
                  });
                },
                validator: (value) =>
                    value!.isEmpty ? "Please enter count" : null,
              ),
              const SizedBox(height: 12),

              // Dynamic Majoor Name Fields
              ...List.generate(majoorCount, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: "Majoor Name ${index + 1}",
                    ),
                    onChanged: (value) {
                      majoorNames[index] = value;
                    },
                  ),
                );
              }),

              const SizedBox(height: 12),

              // Date Picker
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: "Date"),
                  child: Text(
                    selectedDate == null
                        ? "Select Date"
                        : DateFormat('MM/dd/yyyy').format(selectedDate!),
                    style: TextStyle(
                      color:
                          selectedDate == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save / Cancel buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // TODO: Save attendance API call
                        print("Site: $siteName");
                        print("User: ${widget.username}");
                        print("Status: $status");
                        print("Count: $majoorCount");
                        print("Names: $majoorNames");
                        print("Date: $selectedDate");

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Attendance Saved")),
                        );
                      }
                    },
                    child: const Text("Save"),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
