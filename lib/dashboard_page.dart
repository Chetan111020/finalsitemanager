import 'package:flutter/material.dart';
import 'login_page.dart';
import 'daily_activity_updates.dart';
import 'complaint_page.dart';
import 'complaint_list_page.dart';
import 'daily_attendance_add.dart';
import 'attendance_list_page.dart';

class DashboardPage extends StatefulWidget {
  final String username;
  const DashboardPage({super.key, required this.username});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _selectedPage = 'home';
  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _buildPageContent() {
    switch (_selectedPage) {
      case 'daily_updates':
        return const Center(
          child: Text("📅 Daily Updates Page", style: TextStyle(fontSize: 20)),
        );
      case 'add_update':
        return const Center(
          child:
              Text("➕ Add Today's Update Page", style: TextStyle(fontSize: 20)),
        );
      default:
        return Center(
          child: Text(
            "Welcome, ${widget.username}!",
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.username,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              accountEmail: const Text(''),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.blue),
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                setState(() {
                  _selectedPage = 'home';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text("Daily Activity Updates"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const DailyActivityUpdatesPage()),
                );
              },
            ),
            // ✅ NEW MENU ITEM for Daily Attendance Add
            ListTile(
              leading: const Icon(Icons.add_task),
              title: const Text("Add Daily Attendance"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DailyAttendanceAddPage(username: widget.username)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.fact_check),
              title: const Text("Attendance List"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AttendanceListPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.report_problem),
              title: const Text("Complaint"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ComplaintPage(username: widget.username),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.view_list),
              title: const Text("View Complaints"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ComplaintListPage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: _buildPageContent(),
    );
  }
}
