import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// IMPORTANT: For Android Emulator use 10.0.2.2 instead of 127.0.0.1
const String apiUrl = 'http://10.0.2.2:8000/api';

void main() {
  runApp(const EmployeeApp());
}

class EmployeeApp extends StatelessWidget {
  const EmployeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Employee Manager',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool isAuthenticated = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    checkAuth();
  }

  Future<void> checkAuth() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    setState(() {
      isAuthenticated = token != null;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    return isAuthenticated ? const DashboardScreen() : const LoginScreen();
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController(text: 'admin@example.com');
  final passwordController = TextEditingController(text: 'password123');
  bool isLoading = false;

  Future<void> login() async {
    setState(() => isLoading = true);
    try {
      var response = await http.post(
        Uri.parse('$apiUrl/login'),
        headers: {'Accept': 'application/json'},
        body: {'email': emailController.text, 'password': passwordController.text},
      );
      
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['access_token']);
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
        }
      } else if (response.statusCode == 422) {
        // Handle validation error
        var data = json.decode(response.body);
        String errorMsg = data['message'] ?? 'Wrong email or password';
        if (data['errors'] != null && data['errors']['email'] != null) {
          errorMsg = data['errors']['email'][0];
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login Failed: Invalid credentials or server error')));
      }
    } catch (e) {
      String errorText = e.toString();
      if (errorText.contains('failed to fetch')) {
         errorText = 'Network error. Please check your connection or server URL.';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText)));
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : login,
              child: isLoading ? const CircularProgressIndicator() : const Text('Login'),
            )
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List employees = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEmployees();
  }

  Future<void> fetchEmployees() async {
    setState(() => isLoading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    var response = await http.get(
      Uri.parse('$apiUrl/employees'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      try {
        setState(() {
          employees = json.decode(response.body);
          isLoading = false;
        });
      } catch (e) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to parse employees: $e')),
        );
      }
    } else {
      setState(() => isLoading = false);
      if (response.statusCode == 401) logout(); // Token expired
    }
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    await http.post(
      Uri.parse('$apiUrl/logout'),
      headers: {'Authorization': 'Bearer $token'},
    );
    await prefs.remove('token');
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  Future<void> deleteEmployee(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    await http.delete(
      Uri.parse('$apiUrl/employees/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    fetchEmployees();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: logout)
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: employees.length,
            itemBuilder: (context, index) {
              var emp = employees[index];
              // Requirement: Green flag for active employees > 5 years
              bool isGreen = emp['is_flagged_green'] == true;

              return Card(
                color: isGreen ? Colors.green.shade100 : Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isGreen ? Colors.green : Colors.blue,
                    child: Text(emp['name'][0]),
                  ),
                  title: Text(emp['name'], style: TextStyle(fontWeight: isGreen ? FontWeight.bold : FontWeight.normal)),
                  subtitle: Text('${emp['position']} • ${emp['department']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (_) => EmployeeFormScreen(employee: emp))
                        ).then((_) => fetchEmployees()),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteEmployee(emp['id']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context, 
          MaterialPageRoute(builder: (_) => const EmployeeFormScreen())
        ).then((_) => fetchEmployees()),
      ),
    );
  }
}

class EmployeeFormScreen extends StatefulWidget {
  final Map? employee;
  const EmployeeFormScreen({super.key, this.employee});

  @override
  _EmployeeFormScreenState createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final departmentController = TextEditingController();
  final positionController = TextEditingController();
  final joinDateController = TextEditingController();
  bool isActive = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.employee != null) {
      nameController.text = widget.employee!['name'];
      emailController.text = widget.employee!['email'];
      departmentController.text = widget.employee!['department'] ?? '';
      positionController.text = widget.employee!['position'] ?? '';
      joinDateController.text = widget.employee!['joining_date'].toString().split('T')[0];
      isActive = widget.employee!['is_active'] == 1 || widget.employee!['is_active'] == true;
    } else {
      joinDateController.text = DateTime.now().toString().split(' ')[0];
    }
  }

  Future<void> save() async {
    setState(() => isSaving = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    Map<String, dynamic> body = {
      'name': nameController.text,
      'email': emailController.text,
      'department': departmentController.text,
      'position': positionController.text,
      'joining_date': joinDateController.text,
      'is_active': isActive ? '1' : '0'
    };

    http.Response response;
    if (widget.employee == null) {
      response = await http.post(
        Uri.parse('$apiUrl/employees'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
        body: body,
      );
    } else {
      response = await http.put(
        Uri.parse('$apiUrl/employees/${widget.employee!['id']}'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
        body: body,
      );
    }

    setState(() => isSaving = false);

    if (response.statusCode == 200 || response.statusCode == 201) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${response.body}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.employee == null ? 'Add Employee' : 'Edit Employee')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: departmentController, decoration: const InputDecoration(labelText: 'Department')),
            TextField(controller: positionController, decoration: const InputDecoration(labelText: 'Position')),
            TextField(controller: joinDateController, decoration: const InputDecoration(labelText: 'Joining Date (YYYY-MM-DD)')),
            SwitchListTile(
              title: const Text('Active Status'),
              value: isActive,
              onChanged: (val) => setState(() => isActive = val),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isSaving ? null : save,
              child: isSaving ? const CircularProgressIndicator() : const Text('Save Employee'),
            )
          ],
        ),
      ),
    );
  }
}
