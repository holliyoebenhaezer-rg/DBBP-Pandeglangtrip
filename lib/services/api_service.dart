import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/destination_model.dart';
import 'package:flutter/foundation.dart'; 

class ApiService {

  static String get baseUrl {
    if (kIsWeb) {
      return "http://localhost/pandeglang_api"; 
    } else {
      return "http://10.0.2.2/pandeglang_api";
    }
  }

  // LOGIN
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print("Mencoba login ke: $baseUrl/login.php");
      
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: {'email': email, 'password': password},
      );

      print("Status Code: ${response.statusCode}"); 
      print("Response: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'success': false, 'message': 'Server Error: ${response.statusCode}'};
      }
    } catch (e) {
      print("Error koneksi: $e");
      return {'success': false, 'message': 'Gagal koneksi ke server: $e'};
    }
  }

  // GET DESTINATIONS
  Future<List<Destination>> getDestinations() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_destinations.php'));
      
      if (response.statusCode == 200) {
        List body = jsonDecode(response.body);
        return body.map((e) => Destination.fromJson(e)).toList();
      } else {
        print("Gagal Get Data: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Error Get Destinations: $e");
      return [];
    }
  }

  // CREATE BOOKING
  Future<bool> createBooking(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create_booking.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(response.body);
        return result['success'] ?? false;
      } else {
        print("Gagal Booking: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error Booking: $e");
      return false;
    }
  }

  // History
Future<List<dynamic>> getHistory(String email) async {
  final response = await http.get(Uri.parse('$baseUrl/get_history.php?email=$email'));
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    return [];
  }
}
}