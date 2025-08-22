import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DailyAttendanceAddPage extends StatefulWidget {
  final String username;

  const DailyAttendanceAddPage({super.key, required this.username});

  @override
  State<DailyAttendanceAddPage> createState() => _DailyAttendanceAddPageState();
}

class _DailyAttendanceAddPageState extends State<DailyAttendanceAddPage> {
  final _formKey = GlobalKey<FormState>();

  String? siteId;
  String? status;
  int majoorCount = 0;
  List<String> majoorNames = [];
  List<String> uparKaList = [];
  DateTime? selectedDate;

  List<Map<String, dynamic>> siteOptions = [];
  final List<String> statusOptions = ["Present", "Absent", "Half Day"];

  bool isLoadingSites = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchSites();
  }

  Future<void> _fetchSites() async {
    setState(() => isLoadingSites = true);
    try {
      var response = await http.get(Uri.parse(
          "https://erp.jaygurudevfarshanmart.in/get_sites.php"));
      var data = json.decode(response.body);
      if (data["status"] == "success") {
        setState(() {
          siteOptions = List<Map<String, dynamic>>.from(data["data"]);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load sites")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoadingSites = false);
    }
  }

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

  Future<void> _submitAttendance() async {
    if (!_formKey.currentState!.validate() || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      // ✅ Majoor Names already tracked in majoorNames
      // ✅ Map Name -> UparKa Value
      Map<String, String> uparKaData = {};
      for (int i = 0; i < majoorNames.length; i++) {
        String name = majoorNames[i];
        String upar = uparKaList[i];
        if (name.isNotEmpty) {
          uparKaData[name] = upar;
        }
      }

      var response = await http.post(
        Uri.parse("https://erp.jaygurudevfarshanmart.in/save_attendance.php"),
        body: {
          "site_id": siteId!,
          "username": widget.username,
          "status": status!,
          "majoor_count": majoorCount.toString(),
          "majoor_names": json.encode(majoorNames),
          "upar_ka": json.encode(uparKaData),
          "date": DateFormat('yyyy-MM-dd').format(selectedDate!),
        },
      );

      var data = json.decode(response.body);
      if (data["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Attendance Saved")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Error saving attendance")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Attendance")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isLoadingSites
            ? Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Site Name dropdown from API
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: "Site Name"),
                      items: siteOptions
                          .map((site) => DropdownMenuItem<String>(
                                value: site["id"].toString(),
                                child: Text(site["sitename"]),
                              ))
                          .toList(),
                      value: siteId,
                      onChanged: (value) => setState(() => siteId = value),
                      validator: (value) =>
                          value == null ? "Please select site" : null,
                    ),
                    const SizedBox(height: 12),

                    // User Name - Read only
                    TextFormField(
                      initialValue: widget.username,
                      decoration:
                          const InputDecoration(labelText: "User Name"),
                      readOnly: true,
                    ),
                    const SizedBox(height: 12),

                    // Status dropdown
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: "Status"),
                      items: statusOptions
                          .map((st) => DropdownMenuItem(
                                value: st,
                                child: Text(st),
                              ))
                          .toList(),
                      value: status,
                      onChanged: (value) => setState(() => status = value),
                      validator: (value) =>
                          value == null ? "Please select status" : null,
                    ),
                    const SizedBox(height: 12),

                    // Majoor Count
                    TextFormField(
                      decoration:
                          const InputDecoration(labelText: "Majoor Count"),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        int count = int.tryParse(value) ?? 0;
                        setState(() {
                          majoorCount = count;
                          majoorNames = List.generate(count, (index) => "");
                          uparKaList = List.generate(count, (index) => "");
                        });
                      },
                      validator: (value) =>
                          value!.isEmpty ? "Please enter count" : null,
                    ),
                    const SizedBox(height: 12),

                    // Dynamic Majoor Name + Upar Ka Fields
                    ...List.generate(majoorCount, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: "Majoor Name ${index + 1}",
                                ),
                                onChanged: (value) {
                                  majoorNames[index] = value;
                                },
                                validator: (value) => value!.isEmpty
                                    ? "Enter Majoor Name ${index + 1}"
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: "Upar Ka ${index + 1}",
                                ),
                                onChanged: (value) {
                                  uparKaList[index] = value;
                                },
                                validator: (value) => value!.isEmpty
                                    ? "Enter Upar Ka ${index + 1}"
                                    : null,
                              ),
                            ),
                          ],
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
                              : DateFormat('MM/dd/yyyy')
                                  .format(selectedDate!),
                          style: TextStyle(
                            color: selectedDate == null
                                ? Colors.grey
                                : Colors.black,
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
                          onPressed:
                              isSubmitting ? null : () => _submitAttendance(),
                          child: isSubmitting
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text("Save"),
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
