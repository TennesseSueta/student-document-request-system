import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://student-document-request-system-ychl.onrender.com/api';

  static Uri getAttachmentUri(String filePath) {
    final fileUri = Uri.parse(filePath);

    if (fileUri.hasScheme) {
      return fileUri;
    }

    final apiUri = Uri.parse(baseUrl);

    final serverUri = Uri(
      scheme: apiUri.scheme,
      host: apiUri.host,
      port: apiUri.hasPort ? apiUri.port : null,
    );

    return serverUri.resolve(filePath);
  }

  static String? authToken;

  // STUDENT REGISTRATION
  static Future<Map<String, dynamic>> registerStudent({
    required String firstName,
    required String lastName,
    required String email,
    required String studentId,
    required String course,
    required String yearLevel,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/accounts/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'student_id': studentId,
        'course': course,
        'year_level': yearLevel,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      authToken = data['token'];
    }

    return Map<String, dynamic>.from(data);
  }

  // STUDENT LOGIN
  static Future<Map<String, dynamic>> loginStudent({
    required String studentId,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/accounts/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'student_id': studentId, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      authToken = data['token'];
    }

    return Map<String, dynamic>.from(data);
  }

  // SUBMIT DOCUMENT REQUEST
  static Future<Map<String, dynamic>> submitDocumentRequest({
    required String documentName,
    required String purpose,
    required int numberOfCopies,
    required String preferredDate,
    String remarks = '',
  }) async {
    if (authToken == null) {
      throw Exception('Please log in first.');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/documents/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $authToken',
      },
      body: jsonEncode({
        'document_name': documentName,
        'purpose': purpose,
        'number_of_copies': numberOfCopies,
        'preferred_date': preferredDate,
        'remarks': remarks,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data.toString());
  }

  // GET STUDENT DOCUMENT REQUESTS
  static Future<List<dynamic>> getMyRequests() async {
    if (authToken == null) {
      throw Exception('Please log in first.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/documents/'),
      headers: {'Authorization': 'Token $authToken'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data as List<dynamic>;
    }

    throw Exception(data.toString());
  }

  // UPLOAD DOCUMENT REQUEST ATTACHMENT
  static Future<Map<String, dynamic>> uploadRequestAttachment({
    required int requestId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    if (authToken == null) {
      throw Exception('Please log in first.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/documents/$requestId/attachments/'),
    );

    request.headers['Authorization'] = 'Token $authToken';

    request.files.add(
      http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data.toString());
  }

  // GET STUDENT NOTIFICATIONS
  static Future<List<dynamic>> getMyNotifications() async {
    if (authToken == null) {
      throw Exception('Please log in first.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/documents/notifications/'),
      headers: {'Authorization': 'Token $authToken'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data as List<dynamic>;
    }

    throw Exception(data.toString());
  }

  // MARK NOTIFICATION AS READ
  static Future<Map<String, dynamic>> markNotificationAsRead(
    int notificationId,
  ) async {
    if (authToken == null) {
      throw Exception('Please log in first.');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/documents/notifications/$notificationId/read/'),
      headers: {'Authorization': 'Token $authToken'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data.toString());
  }

  // LOGOUT
  static void logout() {
    authToken = null;
  }
}
