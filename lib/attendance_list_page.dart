import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AttendanceListPage extends StatefulWidget {
  @override
  _AttendanceListPageState createState() => _AttendanceListPageState();
}

class _AttendanceListPageState extends State<AttendanceListPage> {
  List attendanceData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAttendance();
  }

  Future<void> fetchAttendance() async {
    final response = await http.get(
      Uri.parse("https://erp.jaygurudevfarshanmart.in/attendance_list.php"),
    );

    // debug: print full response body so you can inspect JSON structure in console
    debugPrint('attendance_list response: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData["success"] == true || jsonData["data"] != null) {
        setState(() {
          attendanceData = jsonData["data"] ?? jsonData; // tolerate different response shapes
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatMajoorField(dynamic raw) {
    if (raw == null) return "-";

    // If it's already a List
    if (raw is List) {
      return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).join(", ");
    }

    // If it's a String, might be:
    //  - JSON string: '["chetan","shivani"]'
    //  - Comma string: 'chetan,shivani'
    //  - Single name: 'chetan'
    if (raw is String) {
      final s = raw.trim();
      // Try JSON decode if it looks like array
      if (s.startsWith('[') && s.endsWith(']')) {
        try {
          final parsed = json.decode(s);
          if (parsed is List) {
            return parsed.map((e) => e.toString()).where((e) => e.isNotEmpty).join(", ");
          }
        } catch (_) {
          // ignore parse error and fallback
        }
      }
      // If comma separated
      if (s.contains(',')) {
        return s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).join(", ");
      }
      // default return raw string
      return s;
    }

    // fallback
    return raw.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Attendance List")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: attendanceData.length,
              itemBuilder: (context, index) {
                final item = attendanceData[index];

                // Try multiple possible keys — be tolerant to typos
                dynamic rawMajoor = item["majoor_names"] ??
                    item["major_names"] ??
                    item["majoor_name"] ??
                    item["majdoor_names"] ??
                    item["majdoor"] ??
                    item["majoor_names1"] ??
                    item["major_name"]; // extend if you have other variants

                final majoorText = formatMajoorField(rawMajoor);

                final sitename = item["sitename"] ?? item["site_name"] ?? item["name"] ?? "";
                final status = item["status"] ?? "";
                final mcount = item["mcount"]?.toString() ?? item["majoor_count"]?.toString() ?? "-";
                final atDateRaw = item["at_date"] ?? item["date"] ?? "";
                String atDate = "-";
                try {
                  if (atDateRaw != null && atDateRaw.toString().isNotEmpty) {
                    atDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(atDateRaw.toString()));
                  }
                } catch (_) {
                  atDate = atDateRaw.toString();
                }

                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(sitename),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Majdoors: $majoorText"),
                        Text("Status: $status"),
                        Text("Count: $mcount"),
                        Text("Date: $atDate"),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
