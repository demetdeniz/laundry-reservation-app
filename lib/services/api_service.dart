import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000';

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    String role = 'student'
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['error'] ?? 'Kayıt oluşturulamadı');
    }
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['error'] ?? 'Giriş yapılamadı');
    }
  }

  // TÜM MAKİNELERİ GETİR
  static Future<List<dynamic>> getMachines() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/machines'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Makineler alınamadı');
    }
  }

  // MAKİNE EKLE
  static Future<void> addMachine({
    required String name,
    required String type,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/machines'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'type': type,
      }),
    );

    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Makine eklenemedi');
    }
  }

  // MAKİNE SİL
  static Future<void> deleteMachine(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/machines/$id'),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Makine silinemedi');
    }
  }

  // MAKİNE ARIZA DURUMU GÜNCELLE
  static Future<void> updateMachineStatus({
    required int id,
    required bool isBroken,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/machines/$id/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'is_broken': isBroken,
      }),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Makine durumu güncellenemedi');
    }
  }

  // REZERVASYON EKLE
  static Future<void> createReservation({
    required String email,
    required String machineName,
    required String type,
    required int duration,
    required String time,
    required int start,
    required int end,
    required String date,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/reservations'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_email': email,
        'machine_name': machineName,
        'reservation_type': type,
        'duration': duration,
        'time': time,
        'start_minutes': start,
        'end_minutes': end,
        'date': date,
      }),
    );

    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Rezervasyon oluşturulamadı');
    }
  }

  // KULLANICI REZERVASYONLARI
  static Future<List<dynamic>> getReservations(String email) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/reservations/$email'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Rezervasyonlar alınamadı');
    }
  }

  // TÜM REZERVASYONLAR (ADMIN)
  static Future<List<dynamic>> getAllReservations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/reservations'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Tüm rezervasyonlar alınamadı');
    }
  }

  // REZERVASYON SİL
  static Future<void> deleteReservation(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/reservations/$id'),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Rezervasyon silinemedi');
    }
  }
}