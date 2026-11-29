import 'dart:convert';
import 'package:http/http.dart' as http;

// URL de la nube en Render conectada a Supabase 24/7
String baseUrl = 'https://finca-la-reina.onrender.com';

class GanadoModel {
  final String? id;
  final String numeroArete;
  final String? numeroAnimal;     // Núm. de animal/lote en subasta (ej: 352, 470)
  final String? vendedor;         // Código o nombre del vendedor (ej: 1817)
  final String? cedulaVendedor;   // Cédula o contacto del vendedor
  final String? numeroFactura;    // Factura o subasta (ej: 146170 / UPZA)
  final String? nombre;
  final String tipoRaza;
  final String color;
  final double pesoKg;
  final double precioKilo;
  final double? valorTotal;
  final String? fechaRegistro;
  final String? observaciones;
  final String? foto;

  GanadoModel({
    this.id,
    required this.numeroArete,
    this.numeroAnimal,
    this.vendedor,
    this.cedulaVendedor,
    this.numeroFactura,
    this.nombre,
    required this.tipoRaza,
    required this.color,
    required this.pesoKg,
    required this.precioKilo,
    this.valorTotal,
    this.fechaRegistro,
    this.observaciones,
    this.foto,
  });

  factory GanadoModel.fromJson(Map<String, dynamic> json) {
    return GanadoModel(
      id: json['id'],
      numeroArete: json['numero_arete'] ?? '',
      numeroAnimal: json['numero_animal'],
      vendedor: json['vendedor'],
      cedulaVendedor: json['cedula_vendedor'],
      numeroFactura: json['numero_factura'],
      nombre: json['nombre'],
      tipoRaza: json['tipo_raza'] ?? 'No definida',
      color: json['color'] ?? 'No definido',
      pesoKg: (json['peso_kg'] as num?)?.toDouble() ?? 0.0,
      precioKilo: (json['precio_kilo'] as num?)?.toDouble() ?? 0.0,
      valorTotal: json['valor_total'] != null
          ? (json['valor_total'] as num).toDouble()
          : null,
      fechaRegistro: json['fecha_registro'],
      observaciones: json['observaciones'],
      foto: json['foto'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numero_arete': numeroArete,
      if (numeroAnimal != null && numeroAnimal!.isNotEmpty)
        'numero_animal': numeroAnimal,
      if (vendedor != null && vendedor!.isNotEmpty)
        'vendedor': vendedor,
      if (cedulaVendedor != null && cedulaVendedor!.isNotEmpty)
        'cedula_vendedor': cedulaVendedor,
      if (numeroFactura != null && numeroFactura!.isNotEmpty)
        'numero_factura': numeroFactura,
      if (nombre != null && nombre!.isNotEmpty) 'nombre': nombre,
      'tipo_raza': tipoRaza,
      'color': color,
      'peso_kg': pesoKg,
      'precio_kilo': precioKilo,
      if (observaciones != null && observaciones!.isNotEmpty)
        'observaciones': observaciones,
      if (foto != null && foto!.isNotEmpty) 'foto': foto,
    };
  }
}

class ApiService {
  static Future<List<GanadoModel>> listarGanado() async {
    final res = await http.get(Uri.parse('$baseUrl/ganado/'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => GanadoModel.fromJson(e)).toList();
    }
    throw Exception('Error al listar ganado: ${res.statusCode}');
  }

  static Future<GanadoModel> crearGanado(GanadoModel item) async {
    final res = await http.post(
      Uri.parse('$baseUrl/ganado/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode == 201) {
      return GanadoModel.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    final err = jsonDecode(utf8.decode(res.bodyBytes));
    throw Exception(err['detail'] ?? 'Error al crear');
  }

  static Future<GanadoModel> actualizarGanado(String id, GanadoModel item) async {
    final res = await http.put(
      Uri.parse('$baseUrl/ganado/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode == 200) {
      return GanadoModel.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    final err = jsonDecode(utf8.decode(res.bodyBytes));
    throw Exception(err['detail'] ?? 'Error al actualizar');
  }

  static Future<void> eliminarGanado(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/ganado/$id'));
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Error al eliminar');
    }
  }
}
