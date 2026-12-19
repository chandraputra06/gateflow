import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/pengunjung.dart';

class ApiService {
  // Pakai localhost untuk iOS Simulator.
  // Jika tes di HP fisik via USB, ganti dengan IP lokal MacBook (misal: http://192.168.1.5:3000)
  static const String baseUrl = 'http://localhost:3000';
  static const Duration _timeout = Duration(seconds: 5);

  /// GET /pengunjung
  static Future<List<Pengunjung>> getPengunjung() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/pengunjung'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => Pengunjung.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat data (Status ${response.statusCode}).');
      }
    } on TimeoutException {
      throw Exception('Koneksi timeout. Sinyal lemah atau server lambat merespons.');
    } on SocketException {
      throw Exception('Tidak dapat terhubung ke server. Periksa koneksi atau pastikan backend menyala.');
    }
  }

  /// PATCH /pengunjung/:id/checkin
  static Future<Pengunjung> checkIn(int id) async {
    try {
      final response = await http
          .patch(Uri.parse('$baseUrl/pengunjung/$id/checkin'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return Pengunjung.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Data pengunjung tidak ditemukan.');
      } else {
        throw Exception('Gagal check-in (Status ${response.statusCode}).');
      }
    } on TimeoutException {
      throw Exception('Waktu check-in habis. Silakan coba lagi.');
    } on SocketException {
      throw Exception('Koneksi terputus. Gagal mengirim data check-in.');
    }
  }
}