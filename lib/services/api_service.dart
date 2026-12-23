import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // GET: Retrieve sample data
  static Future<Map<String, dynamic>> getPost() async {
    final url = Uri.parse(
      'https://jsonplaceholder.typicode.com/posts/1',
    );

    final http.Response response;
    try {
      response = await http.get(url);
    } catch (e) {
      throw Exception('GET request failed. Check your internet connection.');
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Unable to retrieve data: ${response.statusCode}');
  }

  // POST: Send sample data
  static Future<Map<String, dynamic>> createPost() async {
    final url = Uri.parse(
      'https://jsonplaceholder.typicode.com/posts',
    );

    final http.Response response;
    try {
      response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'title': 'MedTime',
          'body': 'Medicine Reminder Application',
          'userId': 1,
        }),
      );
    } catch (e) {
      throw Exception('POST request failed. Check your internet connection.');
    }

    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Unable to send data: ${response.statusCode}');
  }
}
