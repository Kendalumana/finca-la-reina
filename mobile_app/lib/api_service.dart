import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// Si estamos probando en Edge/Web usa localhost, en celular usa la IP local
String baseUrl = kIsWeb ? 'http://localhost:8000' : 'http://192.168.100.7:8000';

class GanadoModel {
  final String? id;
  final String numeroArete;
  final String? nombre;
  final String tipoRaza;
  final String color;
  final double pesoKg;
  final double precioKilo;
  final double? valorTotal;
  final String? fechaRegistro;
  final String? observaciones;

  GanadoModel({
    this.id,
    required this.numeroArete,
    this.nombre,
    required this.tipoRaza,
    required this.color,
    required this.pesoKg,
    required this.precioKilo,
    this.valorTotal,
    this.fechaRegistro,
    this.observaciones,
  });

  factory GanadoModel.fromJson(Map<String, dynamic> json) {
    return GanadoModel(
      id: json['id'],
      numeroArete: json['numero_arete'],
      nombre: json['nombre'],
      tipoRaza: json['tipo_raza'],
      color: json['color'],
      pesoKg: (json['peso_kg'] as num).toDouble(),
      precioKilo: (json['precio_kilo'] as num).toDouble(),
      valorTotal: json['valor_total'] != null
          ? (json['valor_total'] as num).toDouble()
          : null,
      fechaRegistro: json['fecha_registro'],
      observaciones: json['observaciones'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numero_arete': numeroArete,
      if (nombre != null && nombre!.isNotEmpty) 'nombre': nombre,
      'tipo_raza': tipoRaza,
      'color': color,
      'peso_kg': pesoKg,
      'precio_kilo': precioKilo,
      if (observaciones != null && observaciones!.isNotEmpty)
        'observaciones': observaciones,
    };
  }
}

class ApiService {
  static Future<List<GanadoModel>> listarGanado() async {
    final response = await http
        .get(Uri.parse('$baseUrl/ganado/'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => GanadoModel.fromJson(e)).toList();
    }
    throw Exception('Error al cargar registros (${response.statusCode})');
  }

  static Future<GanadoModel> crearGanado(GanadoModel g) async {
    final response = await http.post(
      Uri.parse('$baseUrl/ganado/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(g.toJson()),
    );
    if (response.statusCode == 201) {
      return GanadoModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear registro: ${response.body}');
  }

  static Future<GanadoModel> actualizarGanado(String id, GanadoModel g) async {
    final response = await http.put(
      Uri.parse('$baseUrl/ganado/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(g.toJson()),
    );
    if (response.statusCode == 200) {
      return GanadoModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar registro: ${response.body}');
  }

  static Future<void> eliminarGanado(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/ganado/$id'));
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar registro');
    }
  }
}
