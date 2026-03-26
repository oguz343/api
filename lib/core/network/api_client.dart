import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  Future<dynamic> get(String url) async {
    print('GET => $url');
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));
    print('STATUS => ${response.statusCode}');
    print('BODY => ${response.body}');
    return _handleResponse(response);
  }

  Future<dynamic> post(String url, {Map<String, dynamic>? body}) async {
    print('POST => $url');
    print('POST BODY => $body');
    final response = await http
        .post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 10));
    print('STATUS => ${response.statusCode}');
    print('BODY => ${response.body}');
    return _handleResponse(response);
  }

  Future<dynamic> put(String url, {Map<String, dynamic>? body}) async {
    print('PUT => $url');
    print('PUT BODY => $body');
    final response = await http
        .put(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 10));
    print('STATUS => ${response.statusCode}');
    print('BODY => ${response.body}');
    return _handleResponse(response);
  }

  Future<dynamic> delete(String url) async {
    print('DELETE => $url');
    final response = await http
        .delete(Uri.parse(url))
        .timeout(const Duration(seconds: 10));
    print('STATUS => ${response.statusCode}');
    print('BODY => ${response.body}');
    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map<String, dynamic> && body['message'] != null
        ? body['message'].toString()
        : 'Bir hata oluştu. Kod: ${response.statusCode}';

    throw Exception(message);
  }
}