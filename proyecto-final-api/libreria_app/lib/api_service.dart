import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';
import 'models.dart';

class ApiService {
  static String? _token;

  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  static Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // AUTH
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final response = await http.post(
      Uri.parse('${Config.baseUrl}/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success']) {
      await saveToken(data['data']['token']);
      return data;
    }
    throw Exception(data['message'] ?? 'Error al iniciar sesión');
  }

  // BOOKS
  static Future<List<Book>> getBooks({String? search}) async {
    final url = search != null
        ? '${Config.baseUrl}/api/books?search=$search'
        : '${Config.baseUrl}/api/books';

    final response = await http.get(Uri.parse(url), headers: _headers());

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List).map((json) => Book.fromJson(json)).toList();
    }
    throw Exception('Error al obtener libros');
  }

  static Future<Book> getBook(int id) async {
    final response = await http.get(
      Uri.parse('${Config.baseUrl}/api/books/$id'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Book.fromJson(data['data']);
    }
    throw Exception('Error al obtener libro');
  }

  static Future<Map<String, dynamic>> createBook(Book book, File? image) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${Config.baseUrl}/api/books'),
      );

      // Headers
      request.headers['Authorization'] = 'Bearer $_token';

      // Campos del libro
      request.fields['title'] = book.title;
      request.fields['author'] = book.author;
      if (book.isbn != null) request.fields['isbn'] = book.isbn!;
      if (book.year != null) request.fields['year'] = book.year.toString();
      if (book.genre != null) request.fields['genre'] = book.genre!;
      if (book.description != null)
        request.fields['description'] = book.description!;
      request.fields['available'] = book.available.toString();

      // Imagen
      if (image != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error al crear libro');
      }
    } catch (e) {
      throw Exception('Error al crear libro: $e');
    }
  }

  static Future<Map<String, dynamic>> updateBook(
      int id, Book book, File? image) async {
    try {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('${Config.baseUrl}/api/books/$id'),
      );

      request.headers['Authorization'] = 'Bearer $_token';

      request.fields['title'] = book.title;
      request.fields['author'] = book.author;
      if (book.isbn != null) request.fields['isbn'] = book.isbn!;
      if (book.year != null) request.fields['year'] = book.year.toString();
      if (book.genre != null) request.fields['genre'] = book.genre!;
      if (book.description != null)
        request.fields['description'] = book.description!;
      request.fields['available'] = book.available.toString();

      if (image != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error al actualizar libro');
      }
    } catch (e) {
      throw Exception('Error al actualizar libro: $e');
    }
  }

  static Future<void> deleteBook(int id) async {
    final response = await http.delete(
      Uri.parse('${Config.baseUrl}/api/books/$id'),
      headers: _headers(),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al eliminar libro');
    }
  }

  // STUDENTS
  static Future<List<Student>> getStudents({String? search}) async {
    final url = search != null
        ? '${Config.baseUrl}/api/students?search=$search'
        : '${Config.baseUrl}/api/students';

    final response = await http.get(Uri.parse(url), headers: _headers());

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List)
          .map((json) => Student.fromJson(json))
          .toList();
    }
    throw Exception('Error al obtener estudiantes');
  }

  static Future<Student> getStudent(int id) async {
    final response = await http.get(
      Uri.parse('${Config.baseUrl}/api/students/$id'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Student.fromJson(data['data']);
    }
    throw Exception('Error al obtener estudiante');
  }

  static Future<Map<String, dynamic>> createStudent(
      Student student, File? image) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${Config.baseUrl}/api/students'),
      );

      request.headers['Authorization'] = 'Bearer $_token';

      request.fields['first_name'] = student.firstName;
      request.fields['last_name'] = student.lastName;
      request.fields['email'] = student.email;
      request.fields['student_code'] = student.studentCode;
      if (student.phone != null) request.fields['phone'] = student.phone!;
      if (student.career != null) request.fields['career'] = student.career!;
      if (student.semester != null)
        request.fields['semester'] = student.semester.toString();
      request.fields['active'] = student.active.toString();

      if (image != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error al crear estudiante');
      }
    } catch (e) {
      throw Exception('Error al crear estudiante: $e');
    }
  }

  static Future<Map<String, dynamic>> updateStudent(
      int id, Student student, File? image) async {
    try {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('${Config.baseUrl}/api/students/$id'),
      );

      request.headers['Authorization'] = 'Bearer $_token';

      request.fields['first_name'] = student.firstName;
      request.fields['last_name'] = student.lastName;
      request.fields['email'] = student.email;
      request.fields['student_code'] = student.studentCode;
      if (student.phone != null) request.fields['phone'] = student.phone!;
      if (student.career != null) request.fields['career'] = student.career!;
      if (student.semester != null)
        request.fields['semester'] = student.semester.toString();
      request.fields['active'] = student.active.toString();

      if (image != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error al actualizar estudiante');
      }
    } catch (e) {
      throw Exception('Error al actualizar estudiante: $e');
    }
  }

  static Future<void> deleteStudent(int id) async {
    final response = await http.delete(
      Uri.parse('${Config.baseUrl}/api/students/$id'),
      headers: _headers(),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al eliminar estudiante');
    }
  }
}
