import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/api_service.dart';

void main() {
  runApp(const StudentDocumentApp());
}

// DEMO REQUEST STORAGE: data remains available while the app is running.
// A database will replace this temporary list in the backend stage.
class DocumentRequest {
  final String document;
  final String purpose;
  final int copies;
  final DateTime preferredDate;
  final String remarks;
  final DateTime submittedAt;
  String status;

  DocumentRequest({
    required this.document,
    required this.purpose,
    required this.copies,
    required this.preferredDate,
    required this.remarks,
    required this.submittedAt,
    this.status = 'Pending',
  });
}

final List<DocumentRequest> demoRequests = [];

class StudentDocumentApp extends StatelessWidget {
  const StudentDocumentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Document Request System',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF164734),
          surface: const Color(0xFFFFFEFA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F4E9),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF164734),
          foregroundColor: Color(0xFFFFFEFA),
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFEFA),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFFEFA),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
            borderSide: BorderSide(color: Color(0xFFD8DFD3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
            borderSide: BorderSide(color: Color(0xFFD8DFD3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
            borderSide: BorderSide(color: Color(0xFF164734), width: 1.6),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// -----------------------------------------------------------------------------
// LOGIN SCREEN
// -----------------------------------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController studentIdController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  bool hidePassword = true;
  bool isLoggingIn = false;

  @override
  void dispose() {
    studentIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // REAL DJANGO LOGIN
  Future<void> login() async {
    if (studentIdController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your Student ID and password.'),
        ),
      );
      return;
    }

    setState(() {
      isLoggingIn = true;
    });

    try {
      final result = await ApiService.loginStudent(
        studentId: studentIdController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      if (result['token'] != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                StudentDashboard(studentId: result['student_id'].toString()),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error']?.toString() ??
                  'Login failed. Please check your credentials.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoggingIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const SizedBox(height: 25),

                  Image.asset(
                    'lib/services/assets/document_logo.png',
                    height: 112,
                    width: 112,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 92,
                        width: 92,
                        decoration: BoxDecoration(
                          color: const Color(0xFF164734),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.description_rounded,
                          color: Color(0xFFFFF8E8),
                          size: 52,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'STUDENT PORTAL',
                    style: GoogleFonts.montserrat(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF164734),
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Document Request Management System',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 15,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 22),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: double.infinity,
                      height: 138,
                      child: Image.asset(
                        'lib/services/assets/usm_campus_gate.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFE8F0E7),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.account_balance_rounded,
                              color: Color(0xFF164734),
                              size: 54,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome Back!',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF103A2B),
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Log in to request and track your academic documents.',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),

                        const SizedBox(height: 28),

                        const Text(
                          'Student ID',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),

                        const SizedBox(height: 9),

                        TextField(
                          controller: studentIdController,
                          enabled: !isLoggingIn,
                          decoration: InputDecoration(
                            hintText: 'Enter your Student ID',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFFFFEFA),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Password',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),

                        const SizedBox(height: 9),

                        TextField(
                          controller: passwordController,
                          enabled: !isLoggingIn,
                          obscureText: hidePassword,
                          onSubmitted: (_) {
                            if (!isLoggingIn) login();
                          },
                          decoration: InputDecoration(
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  hidePassword = !hidePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFFFFEFA),
                          ),
                        ),

                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isLoggingIn ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF164734),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFF164734)
                                  .withValues(alpha: 0.6),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isLoggingIn
                                ? const SizedBox(
                                    height: 23,
                                    width: 23,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'LOG IN',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      letterSpacing: 1,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        Center(
                          child: TextButton(
                            onPressed: isLoggingIn
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RegistrationScreen(),
                                      ),
                                    );
                                  },
                            child: const Text(
                              'New student? Create an account',
                              style: TextStyle(
                                color: Color(0xFF164734),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'STUDENT DOCUMENT REQUEST SYSTEM',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black45,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Academic Records • Easy • Convenient',
                    style: TextStyle(fontSize: 11, color: Colors.black38),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// STUDENT REGISTRATION SCREEN
// -----------------------------------------------------------------------------

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final studentIdController = TextEditingController();
  final emailController = TextEditingController();
  final courseController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? selectedYear;

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isRegistering = false;

  final List<String> yearLevels = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    '5th Year',
  ];

  @override
  void dispose() {
    nameController.dispose();
    studentIdController.dispose();
    emailController.dispose();
    courseController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // REGISTER STUDENT USING DJANGO API
  Future<void> registerAccount() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final fullName = nameController.text.trim();
    final nameParts = fullName.split(RegExp(r'\s+'));

    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    setState(() {
      isRegistering = true;
    });

    try {
      final result = await ApiService.registerStudent(
        firstName: firstName,
        lastName: lastName,
        email: emailController.text.trim(),
        studentId: studentIdController.text.trim(),
        course: courseController.text.trim(),
        yearLevel: selectedYear!,
        password: passwordController.text,
      );

      if (!mounted) return;

      if (result['token'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student account created successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>
                StudentDashboard(studentId: result['student_id'].toString()),
          ),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['detail']?.toString() ?? result.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isRegistering = false;
        });
      }
    }
  }

  InputDecoration fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: const Color(0xFFFFFEFA),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F4E9),
        foregroundColor: const Color(0xFF164734),
        elevation: 0,
        title: const Text('Student Registration'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Icon(
                          Icons.person_add_alt_1,
                          size: 55,
                          color: Color(0xFF164734),
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Center(
                        child: Text(
                          'Create Student Account',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF164734),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Center(
                        child: Text(
                          'Fill in your information to register.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),

                      const SizedBox(height: 28),

                      const Text('Complete Name'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: nameController,
                        enabled: !isRegistering,
                        decoration: fieldDecoration(
                          'Enter your complete name',
                          Icons.person_outline,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your complete name.';
                          }
                          if (value.trim().split(RegExp(r'\s+')).length < 2) {
                            return 'Please enter your first and last name.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Student ID'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: studentIdController,
                        enabled: !isRegistering,
                        decoration: fieldDecoration(
                          'Enter your Student ID',
                          Icons.badge_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your Student ID.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Email Address'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: emailController,
                        enabled: !isRegistering,
                        keyboardType: TextInputType.emailAddress,
                        decoration: fieldDecoration(
                          'Enter your email address',
                          Icons.email_outlined,
                        ),
                        validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                  .hasMatch(value.trim())) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Course / Program'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: courseController,
                        enabled: !isRegistering,
                        decoration: fieldDecoration(
                          'e.g. BS Information Technology',
                          Icons.school_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your course.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Year Level'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: selectedYear,
                        decoration: fieldDecoration(
                          'Select your year level',
                          Icons.calendar_today_outlined,
                        ),
                        items: yearLevels.map((year) {
                          return DropdownMenuItem<String>(
                            value: year,
                            child: Text(year),
                          );
                        }).toList(),
                        onChanged: isRegistering
                            ? null
                            : (value) {
                                setState(() {
                                  selectedYear = value;
                                });
                              },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select your year level.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Password'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordController,
                        enabled: !isRegistering,
                        obscureText: hidePassword,
                        decoration:
                            fieldDecoration(
                              'Create a password',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  hidePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    hidePassword = !hidePassword;
                                  });
                                },
                              ),
                            ),
                        validator: (value) {
                          if (value == null || value.length < 8) {
                            return 'Password must be at least 8 characters.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Confirm Password'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: confirmPasswordController,
                        enabled: !isRegistering,
                        obscureText: hideConfirmPassword,
                        decoration:
                            fieldDecoration(
                              'Confirm your password',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  hideConfirmPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    hideConfirmPassword = !hideConfirmPassword;
                                  });
                                },
                              ),
                            ),
                        validator: (value) {
                          if (value != passwordController.text) {
                            return 'Passwords do not match.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isRegistering ? null : registerAccount,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF164734),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFF164734)
                                .withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isRegistering
                              ? const SizedBox(
                                  height: 23,
                                  width: 23,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'CREATE ACCOUNT',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Center(
                        child: TextButton(
                          onPressed: isRegistering
                              ? null
                              : () {
                                  Navigator.pop(context);
                                },
                          child: const Text(
                            'Already have an account? Log in',
                            style: TextStyle(color: Color(0xFF164734)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// STUDENT DASHBOARD
// -----------------------------------------------------------------------------

class StudentDashboard extends StatefulWidget {
  final String studentId;

  const StudentDashboard({super.key, required this.studentId});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  late Future<List<dynamic>> requestsFuture;

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  void loadRequests() {
    requestsFuture = ApiService.getMyRequests();
  }

  void refreshRequests() {
    setState(() {
      loadRequests();
    });
  }

  // DASHBOARD STATISTICS CARD
  Widget statCard({
    required IconData icon,
    required String title,
    required String count,
    required Color color,
  }) {
    return Container(
      width: 145,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            count,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF103A2B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // REQUEST STATUS CHIP
  Widget statusChip(String status) {
    Color color;

    switch (status.toLowerCase()) {
      case 'for processing':
        color = Colors.blue;
        break;
      case 'ready for release':
      case 'released':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'under verification':
        color = Colors.deepOrange;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // RECENT REQUEST CARD
  Widget recentRequestCard(Map<String, dynamic> request) {
    final document = request['document_name']?.toString() ?? 'Unknown document';

    final purpose = request['purpose']?.toString() ?? 'Not specified';

    final copies = request['number_of_copies']?.toString() ?? '1';

    final status = request['status']?.toString() ?? 'Pending';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.description, color: Color(0xFF164734)),
        title: Text(
          document,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$copies cop(y/ies) • $purpose'),
        trailing: statusChip(status),
      ),
    );
  }

  // DASHBOARD CONTENT
  Widget dashboardContent(List<dynamic> requests) {
    final totalRequests = requests.length;

    final pendingCount = requests.where((request) {
      final status = request['status']?.toString().toLowerCase();
      return status == 'submitted' || status == 'under verification';
    }).length;

    final processingCount = requests.where((request) {
      return request['status']?.toString().toLowerCase() == 'for processing';
    }).length;

    final completedCount = requests.where((request) {
      final status = request['status']?.toString().toLowerCase();
      return status == 'ready for release' || status == 'released';
    }).length;

    final recentRequests = requests.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // WELCOME SECTION
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF164734),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WELCOME BACK!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Hello, Student!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Student ID: ${widget.studentId}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Request your academic documents and '
                      'conveniently monitor their status.',
                      style: TextStyle(color: Colors.white, height: 1.5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // REQUEST OVERVIEW
              const Text(
                'Request Overview',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF103A2B),
                ),
              ),

              const SizedBox(height: 14),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  statCard(
                    icon: Icons.folder_outlined,
                    title: 'Total Requests',
                    count: totalRequests.toString(),
                    color: const Color(0xFF164734),
                  ),
                  statCard(
                    icon: Icons.schedule,
                    title: 'Awaiting Review',
                    count: pendingCount.toString(),
                    color: Colors.orange,
                  ),
                  statCard(
                    icon: Icons.autorenew,
                    title: 'For Processing',
                    count: processingCount.toString(),
                    color: Colors.blue,
                  ),
                  statCard(
                    icon: Icons.check_circle_outline,
                    title: 'Ready / Released',
                    count: completedCount.toString(),
                    color: Colors.green,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // QUICK ACTIONS
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF103A2B),
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DocumentCatalogScreen(),
                      ),
                    );

                    if (!mounted) return;
                    refreshRequests();
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('REQUEST NEW DOCUMENT'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF164734),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyRequestsScreen(),
                      ),
                    );

                    if (!mounted) return;
                    refreshRequests();
                  },
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('VIEW MY REQUESTS'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF164734),
                    side: const BorderSide(color: Color(0xFF164734)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // RECENT REQUESTS
              const Text(
                'Recent Requests',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF103A2B),
                ),
              ),

              const SizedBox(height: 12),

              if (recentRequests.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 42,
                        color: Colors.black38,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No document requests yet.',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Your submitted requests will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black45, fontSize: 12),
                      ),
                    ],
                  ),
                )
              else
                ...recentRequests.map((request) {
                  return recentRequestCard(Map<String, dynamic>.from(request));
                }),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'STUDENT DOCUMENT REQUEST SYSTEM',
                  style: TextStyle(
                    color: Colors.black45,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF164734),
        foregroundColor: Colors.white,
        title: const Text(
          'Student Portal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          FutureBuilder<List<dynamic>>(
            future: ApiService.getMyNotifications(),
            builder: (context, snapshot) {
              final notifications = snapshot.data ?? [];
              final unreadCount = notifications.where((item) {
                return item['is_read'] == false;
              }).length;

              return IconButton(
                tooltip: 'Notifications',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                  if (mounted) setState(() {});
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_outlined),
                    if (unreadCount > 0)
                      Positioned(
                        right: -7,
                        top: -5,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 17,
                            minHeight: 17,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Refresh Dashboard',
            icon: const Icon(Icons.refresh),
            onPressed: refreshRequests,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              ApiService.logout();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: requestsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 50,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to load dashboard data.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: refreshRequests,
                        icon: const Icon(Icons.refresh),
                        label: const Text('TRY AGAIN'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return dashboardContent(snapshot.data ?? []);
          },
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// STUDENT NOTIFICATIONS SCREEN
// -----------------------------------------------------------------------------

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<dynamic>> notificationsFuture;
  final Set<int> updatingIds = {};

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  void loadNotifications() {
    notificationsFuture = ApiService.getMyNotifications();
  }

  Future<void> refreshNotifications() async {
    setState(loadNotifications);
    await notificationsFuture;
  }

  String formatNotificationDate(String? value) {
    if (value == null || value.isEmpty) return 'Date unavailable';
    final parsed = DateTime.tryParse(value)?.toLocal();
    if (parsed == null) return value;

    final date = '${parsed.day}/${parsed.month}/${parsed.year}';
    final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final minute = parsed.minute.toString().padLeft(2, '0');
    final period = parsed.hour >= 12 ? 'PM' : 'AM';
    return '$date • $hour:$minute $period';
  }

  Future<void> markAsRead(Map<String, dynamic> notification) async {
    final id = int.tryParse(notification['id'].toString());
    if (id == null || notification['is_read'] == true) return;

    setState(() => updatingIds.add(id));

    try {
      await ApiService.markNotificationAsRead(id);
      if (!mounted) return;
      setState(() {
        notification['is_read'] = true;
        updatingIds.remove(id);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => updatingIds.remove(id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update notification: $error')),
      );
    }
  }

  Widget notificationCard(Map<String, dynamic> notification) {
    final isRead = notification['is_read'] == true;
    final title = notification['title']?.toString() ?? 'Notification';
    final message = notification['message']?.toString() ?? '';
    final requestNumber = notification['request_number']?.toString() ?? '';
    final createdAt = notification['date_created']?.toString();
    final id = int.tryParse(notification['id'].toString());
    final isUpdating = id != null && updatingIds.contains(id);

    return Card(
      color: isRead ? Colors.white : const Color(0xFFE8F0E7),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isRead || isUpdating ? null : () => markAsRead(notification),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isRead
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: const Color(0xFF164734),
                    size: 25,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF103A2B),
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (!isRead)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF164734),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(message, style: const TextStyle(height: 1.4)),
              if (requestNumber.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Request: $requestNumber',
                  style: const TextStyle(
                    color: Color(0xFF164734),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      formatNotificationDate(createdAt),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  if (isUpdating)
                    const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Text(
                      isRead ? 'Read' : 'Tap to mark as read',
                      style: TextStyle(
                        color: isRead ? Colors.green : const Color(0xFF164734),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget emptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 60, color: Colors.black38),
            SizedBox(height: 12),
            Text(
              'No notifications yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF103A2B),
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Updates about your document requests will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF164734),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh notifications',
            onPressed: () => setState(loadNotifications),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: notificationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to load notifications.',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => setState(loadNotifications),
                        icon: const Icon(Icons.refresh),
                        label: const Text('TRY AGAIN'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final notifications = snapshot.data ?? [];
            if (notifications.isEmpty) return emptyState();

            return RefreshIndicator(
              onRefresh: refreshNotifications,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      return notificationCard(
                        Map<String, dynamic>.from(notifications[index]),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
// DOCUMENT CATALOG SCREEN
// -----------------------------------------------------------------------------

class DocumentCatalogScreen extends StatefulWidget {
  const DocumentCatalogScreen({super.key});

  @override
  State<DocumentCatalogScreen> createState() => _DocumentCatalogScreenState();
}

class _DocumentCatalogScreenState extends State<DocumentCatalogScreen> {
  String? selectedDocument;

  final List<Map<String, dynamic>> documents = [
    {
      'name': 'Transcript of Records (TOR)',
      'description': 'Official record of your academic grades.',
      'icon': Icons.menu_book,
    },
    {
      'name': 'Certificate of Enrollment',
      'description': 'Proof that you are officially enrolled.',
      'icon': Icons.school,
    },
    {
      'name': 'Certificate of Good Moral',
      'description': 'Certification of your good moral standing.',
      'icon': Icons.verified_user,
    },
    {
      'name': 'Diploma',
      'description': 'Official document recognizing graduation.',
      'icon': Icons.workspace_premium,
    },
    {
      'name': 'Certificate of Grades',
      'description': 'Summary of your academic grades.',
      'icon': Icons.grade,
    },
    {
      'name': 'Certificate of Graduation',
      'description': 'Certification confirming graduation.',
      'icon': Icons.emoji_events,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      appBar: AppBar(
        title: const Text('Document Catalog'),
        backgroundColor: const Color(0xFF164734),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Available Documents',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF103A2B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose the academic document you want to request.',
                    style: TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  ...documents.map((document) {
                    final documentName = document['name'] as String;
                    final isSelected = selectedDocument == documentName;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF164734)
                              : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F0E7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              document['icon'] as IconData,
                              color: const Color(0xFF164734),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  documentName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF103A2B),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  document['description'] as String,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      setState(() {
                                        selectedDocument = documentName;
                                      });
                                    },
                                    child: Text(
                                      isSelected ? 'Selected' : 'Select',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(Icons.check_circle, color: Colors.green),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 15),
                  if (selectedDocument != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F0E7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selected Document:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF164734),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(selectedDocument!),
                          const SizedBox(height: 12),
                          const Text(
                            'Ready to request this document?',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DocumentRequestForm(
                                      selectedDocument: selectedDocument!,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.arrow_forward),
                              label: const Text('PROCEED TO REQUEST'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF164734),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DOCUMENT REQUEST FORM
// -----------------------------------------------------------------------------

class DocumentRequestForm extends StatefulWidget {
  final String selectedDocument;

  const DocumentRequestForm({super.key, required this.selectedDocument});

  @override
  State<DocumentRequestForm> createState() => _DocumentRequestFormState();
}

class _DocumentRequestFormState extends State<DocumentRequestForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController copiesController = TextEditingController(
    text: '1',
  );

  final TextEditingController remarksController = TextEditingController();

  String? selectedPurpose;
  DateTime? preferredDate;
  bool isSubmitting = false;

  PlatformFile? selectedAttachment;

  final List<String> purposes = [
    'Employment',
    'Scholarship Application',
    'School Requirement',
    'Transfer to Another School',
    'Personal Use',
    'Other',
  ];

  @override
  void dispose() {
    copiesController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        preferredDate = picked;
      });
    }
  }

  Future<void> pickAttachment() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (!mounted) return;

    if (file == null) {
      return;
    }

    final fileSize = file.lengthSync() ?? await file.length();

    if (!mounted) return;

    if (fileSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to read the selected file.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (fileSize > 5 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File size must not exceed 5 MB.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      selectedAttachment = file;
    });
  }

  Future<void> submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedPurpose == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select the purpose of your request.'),
        ),
      );
      return;
    }

    if (preferredDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your preferred date.')),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final formattedDate =
          '${preferredDate!.year}-'
          '${preferredDate!.month.toString().padLeft(2, '0')}-'
          '${preferredDate!.day.toString().padLeft(2, '0')}';

      final requestData = await ApiService.submitDocumentRequest(
        documentName: widget.selectedDocument,
        purpose: selectedPurpose!,
        numberOfCopies: int.parse(copiesController.text),
        preferredDate: formattedDate,
        remarks: remarksController.text.trim(),
      );

      if (selectedAttachment != null) {
        final requestId = requestData['id'];

        final fileBytes = await selectedAttachment!.xFile.readAsBytes();

        await ApiService.uploadRequestAttachment(
          requestId: requestId,
          fileBytes: fileBytes,
          fileName: selectedAttachment!.name,
        );
      }

      if (!mounted) return;

      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Request Submitted Successfully'),
          content: Text(
            'Document: ${widget.selectedDocument}\n'
            'Purpose: $selectedPurpose\n'
            'Number of copies: ${copiesController.text}\n'
            'Preferred date: ${preferredDate!.day}/'
            '${preferredDate!.month}/${preferredDate!.year}\n\n'
            'Your document request has been successfully saved '
            'to the database. You can track its status in My Requests.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit request: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      appBar: AppBar(
        title: const Text('Document Request Form'),
        backgroundColor: const Color(0xFF164734),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Request Details',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF103A2B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Complete the information below to request your document.',
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'Selected Document',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F0E7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description,
                            color: Color(0xFF164734),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.selectedDocument,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF164734),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Purpose of Request *',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPurpose,
                      decoration: InputDecoration(
                        hintText: 'Select purpose',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: purposes.map((purpose) {
                        return DropdownMenuItem<String>(
                          value: purpose,
                          child: Text(purpose),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedPurpose = value;
                        });
                      },
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Number of Copies *',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: copiesController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter number of copies',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) {
                        final number = int.tryParse(value ?? '');
                        if (number == null || number < 1) {
                          return 'Enter a valid number of copies.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Preferred Date of Release *',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: chooseDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          hintText: 'Choose preferred date',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          suffixIcon: const Icon(Icons.calendar_month),
                        ),
                        child: Text(
                          preferredDate == null
                              ? 'Select a date'
                              : '${preferredDate!.day}/'
                                    '${preferredDate!.month}/'
                                    '${preferredDate!.year}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    const Text(
                      'Supporting Document (Optional)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black26),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: isSubmitting ? null : pickAttachment,
                              icon: const Icon(Icons.attach_file),
                              label: const Text('SELECT SUPPORTING DOCUMENT'),
                            ),
                          ),
                          if (selectedAttachment != null) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.insert_drive_file,
                                  color: Color(0xFF164734),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    selectedAttachment!.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove attachment',
                                  onPressed: isSubmitting
                                      ? null
                                      : () {
                                          setState(() {
                                            selectedAttachment = null;
                                          });
                                        },
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 5),
                          const Text(
                            'Accepted formats: PDF, JPG, JPEG, PNG. Maximum size: 5 MB.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Additional Remarks',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: remarksController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Enter additional information (optional)',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isSubmitting ? null : submitRequest,
                        icon: isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send),
                        label: Text(
                          isSubmitting ? 'SUBMITTING...' : 'SUBMIT REQUEST',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF164734),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Center(
                      child: Text(
                        '* Required fields',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// MY REQUESTS - STUDENT REQUEST TRACKING
// -----------------------------------------------------------------------------

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  late Future<List<dynamic>> requestsFuture;

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  void loadRequests() {
    requestsFuture = ApiService.getMyRequests();
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return 'Not available';
    }

    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) {
      return date;
    }

    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'submitted':
        return Colors.orange;
      case 'under verification':
        return Colors.deepOrange;
      case 'for processing':
        return Colors.blue;
      case 'ready for release':
      case 'released':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget statusChip(String status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 155,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.black38),
            SizedBox(height: 12),
            Text(
              'No requests found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF103A2B),
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Your submitted document requests will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget errorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 55, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'Unable to load requests',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF103A2B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  loadRequests();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('TRY AGAIN'),
            ),
          ],
        ),
      ),
    );
  }

  Widget requestCard(Map<String, dynamic> request) {
    final documentName =
        request['document_name']?.toString() ?? 'Unknown document';
    final purpose = request['purpose']?.toString() ?? 'Not specified';
    final copies = request['number_of_copies']?.toString() ?? '1';
    final preferredDate = request['preferred_date']?.toString();
    final dateRequested = request['date_requested']?.toString();
    final remarks = request['remarks']?.toString() ?? '';
    final status = request['status']?.toString() ?? 'Pending';
    final rejectionReason =
        request['rejection_reason']?.toString().trim() ?? '';
    final releaseDate = request['release_date']?.toString();
    final releasedTo = request['released_to']?.toString() ?? '';
    final deliveryMethod = request['delivery_method']?.toString() ?? '';
    final attachments = (request['attachments'] as List<dynamic>?) ?? [];

    final normalizedStatus = status.trim().toLowerCase();
    final isRejected = normalizedStatus == 'rejected';
    final isReleased = normalizedStatus == 'released';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF164734),
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    documentName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF103A2B),
                    ),
                  ),
                ),
                statusChip(status),
              ],
            ),
            const Divider(height: 24),
            detailRow('Purpose', purpose),
            detailRow('Number of copies', copies),
            detailRow('Preferred release date', formatDate(preferredDate)),
            detailRow('Date submitted', formatDate(dateRequested)),
            if (remarks.isNotEmpty) detailRow('Remarks', remarks),

            if (isRejected) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Rejection Information',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rejectionReason.isNotEmpty
                          ? rejectionReason
                          : 'No specific rejection reason was provided. '
                                'Please contact the Records Office.',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],

            if (isReleased) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Release Information',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    detailRow(
                      'Release date',
                      releaseDate != null && releaseDate.isNotEmpty
                          ? formatDate(releaseDate)
                          : 'Not available',
                    ),
                    detailRow(
                      'Released to',
                      releasedTo.isNotEmpty ? releasedTo : 'Not available',
                    ),
                    detailRow(
                      'Delivery method',
                      deliveryMethod.isNotEmpty
                          ? deliveryMethod
                          : 'Not available',
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),
            const Text(
              'Supporting Attachments',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF103A2B),
              ),
            ),
            const SizedBox(height: 8),
            if (attachments.isEmpty)
              const Text(
                'No attachments uploaded.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              )
            else
              ...attachments.map((attachment) {
                final fileUrl = attachment['file']?.toString() ?? '';
                final fileName = fileUrl.split('/').last;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(
                    Icons.attach_file,
                    color: Color(0xFF164734),
                  ),
                  title: Text(
                    Uri.decodeComponent(fileName),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF164734),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  subtitle: Text(
                    'Uploaded: ${formatDate(attachment['date_uploaded']?.toString())}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: const Icon(
                    Icons.open_in_new,
                    size: 18,
                    color: Color(0xFF164734),
                  ),
                  onTap: () async {
                    if (fileUrl.isEmpty) return;

                    try {
                      final uri = ApiService.getAttachmentUri(fileUrl);
                      final opened = await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );

                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Unable to open this attachment.'),
                          ),
                        );
                      }
                    } catch (error) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Could not open attachment: $error'),
                        ),
                      );
                    }
                  },
                );
              }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4E9),
      appBar: AppBar(
        title: const Text('My Requests'),
        backgroundColor: const Color(0xFF164734),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                loadRequests();
              });
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh requests',
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: requestsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return errorState(snapshot.error.toString());
            }

            final requests = snapshot.data ?? [];

            if (requests.isEmpty) {
              return emptyState();
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = Map<String, dynamic>.from(requests[index]);

                    return requestCard(request);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
