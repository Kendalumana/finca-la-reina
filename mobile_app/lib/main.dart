import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const FincaLaReinaApp());
}

// Formateador de números y moneda con separador de miles (ej: 14000000 -> 14,000,000)
String formatMonto(num valor) {
  final str = valor.toStringAsFixed(0);
  final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  return str.replaceAllMapped(reg, (Match m) => '${m[1]},');
}

class FincaLaReinaApp extends StatelessWidget {
  const FincaLaReinaApp({super.key});

  static const Color oro = Color(0xFFC9A84C);
  static const Color oro2 = Color(0xFFA67C2E);
  static const Color oroTenue = Color(0xFF2A220A);
  static const Color negro = Color(0xFF000000);
  static const Color negro2 = Color(0xFF0E0E0E);
  static const Color negro3 = Color(0xFF161616);
  static const Color negro4 = Color(0xFF222222);
  static const Color negro5 = Color(0xFF2E2E2E);
  static const Color gris1 = Color(0xFFAAAAAA);
  static const Color gris2 = Color(0xFF777777);
  static const Color rojo = Color(0xFFE74C3C);
  static const Color verde = Color(0xFF27AE60);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finca La Reina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: negro2,
        colorScheme: const ColorScheme.dark(
          primary: oro,
          surface: negro3,
        ),
        fontFamily: 'Segoe UI',
        useMaterial3: true,
      ),
      home: const DashboardPrincipal(),
    );
  }
}

// Tipos de animal usados en subastas y fincas de Costa Rica (UPZA / Expo Pococí)
const List<String> kTiposSubasta = [
  'TERNERA',
  'TERNERO',
  'REPASTO',
  'NOVILLO',
  'TORETE',
  'VACA',
  'TORO',
  'MESTIZO',
  'BRAHMAN',
  'CHAROLAIS',
  'ANGUS',
  'GYR (CEBÚ)',
  'SIMMENTAL',
  'JERSEY',
  'HOLSTEIN',
  'PARDO SUIZO',
];

// Colores de subasta ganadera
const List<String> kColoresSubasta = [
  'ROJO',
  'NEGRO',
  'BAYO',
  'PINTO',
  'COLORADO',
  'BLANCO',
  'MARRÓN',
  'HOSCO',
  'BARCINO',
  'SARDO',
  'GRIS',
];

class DashboardPrincipal extends StatefulWidget {
  const DashboardPrincipal({super.key});

  @override
  State<DashboardPrincipal> createState() => _DashboardPrincipalState();
}

class _DashboardPrincipalState extends State<DashboardPrincipal> {
  int _vistaActual = 0; // 0 = Inicio, 1 = Registrar, 2 = Inventario Lista
  List<GanadoModel> _ganado = [];
  bool _cargando = true;
  String? _error;

  // Búsqueda en inventario
  final _busquedaCtrl = TextEditingController();
  String _filtroBusqueda = '';

  // Controladores Formulario
  final _formKey = GlobalKey<FormState>();
  final _numAnimalCtrl = TextEditingController();
  final _areteCtrl = TextEditingController();
  final _vendedorCtrl = TextEditingController();
  final _facturaCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _razaCtrl = TextEditingController(text: 'TERNERA');
  final _colorCtrl = TextEditingController(text: 'ROJO');
  final _pesoCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _fotoBase64;
  bool _guardando = false;

  Uint8List? _decodificarFoto(String? foto) {
    if (foto == null || foto.isEmpty) return null;
    try {
      final clean = foto.contains(',') ? foto.split(',').last : foto;
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  Future<void> _tomarOSeleccionarFoto(
    ImageSource source, {
    required void Function(String?) onResult,
  }) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      onResult(b64);
    } catch (e) {
      _mostrarToast('No se pudo cargar la imagen: $e', esError: true);
    }
  }

  void _verFotoCompleta(Uint8List bytes) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
            IconButton(
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _cargarDatos();
    _busquedaCtrl.addListener(() {
      setState(() => _filtroBusqueda = _busquedaCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    _numAnimalCtrl.dispose();
    _areteCtrl.dispose();
    _vendedorCtrl.dispose();
    _facturaCtrl.dispose();
    _nombreCtrl.dispose();
    _razaCtrl.dispose();
    _colorCtrl.dispose();
    _pesoCtrl.dispose();
    _precioCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final data = await ApiService.listarGanado();
      setState(() => _ganado = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _irA(int index) {
    setState(() => _vistaActual = index);
    if (index == 0 || index == 2) {
      _cargarDatos();
    }
  }

  double get _totalKilos =>
      _ganado.fold(0.0, (acc, g) => acc + g.pesoKg);

  double get _totalValor =>
      _ganado.fold(0.0, (acc, g) => acc + (g.valorTotal ?? (g.pesoKg * g.precioKilo)));

  double get _promedioKilos =>
      _ganado.isEmpty ? 0.0 : _totalKilos / _ganado.length;

  double get _promedioPrecioKilo =>
      _totalKilos == 0 ? 0.0 : _totalValor / _totalKilos;

  double get _formValorCalculado {
    final p = double.tryParse(_pesoCtrl.text) ?? 0.0;
    final k = double.tryParse(_precioCtrl.text) ?? 0.0;
    return p * k;
  }

  List<GanadoModel> get _ganadoFiltrado {
    if (_filtroBusqueda.isEmpty) return _ganado;
    return _ganado.where((g) {
      final arete = g.numeroArete.toLowerCase();
      final numA = (g.numeroAnimal ?? '').toLowerCase();
      final nom = (g.nombre ?? '').toLowerCase();
      final tipo = g.tipoRaza.toLowerCase();
      final col = g.color.toLowerCase();
      final vend = (g.vendedor ?? '').toLowerCase();
      final fact = (g.numeroFactura ?? '').toLowerCase();
      final obs = (g.observaciones ?? '').toLowerCase();
      return arete.contains(_filtroBusqueda) ||
          numA.contains(_filtroBusqueda) ||
          nom.contains(_filtroBusqueda) ||
          tipo.contains(_filtroBusqueda) ||
          col.contains(_filtroBusqueda) ||
          vend.contains(_filtroBusqueda) ||
          fact.contains(_filtroBusqueda) ||
          obs.contains(_filtroBusqueda);
    }).toList();
  }

  Future<void> _guardarNuevo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final nuevo = GanadoModel(
        numeroArete: _areteCtrl.text.trim(),
        numeroAnimal: _numAnimalCtrl.text.trim().isEmpty ? null : _numAnimalCtrl.text.trim(),
        vendedor: _vendedorCtrl.text.trim().isEmpty ? null : _vendedorCtrl.text.trim(),
        numeroFactura: _facturaCtrl.text.trim().isEmpty ? null : _facturaCtrl.text.trim(),
        nombre: _nombreCtrl.text.trim().isEmpty ? null : _nombreCtrl.text.trim(),
        tipoRaza: _razaCtrl.text.trim().toUpperCase(),
        color: _colorCtrl.text.trim().toUpperCase(),
        pesoKg: double.parse(_pesoCtrl.text.trim()),
        precioKilo: double.parse(_precioCtrl.text.trim()),
        observaciones: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
        foto: _fotoBase64,
      );

      await ApiService.crearGanado(nuevo);

      _numAnimalCtrl.clear();
      _areteCtrl.clear();
      _vendedorCtrl.clear();
      _facturaCtrl.clear();
      _nombreCtrl.clear();
      _razaCtrl.text = 'TERNERA';
      _colorCtrl.text = 'ROJO';
      _pesoCtrl.clear();
      _precioCtrl.clear();
      _obsCtrl.clear();
      setState(() => _fotoBase64 = null);

      _mostrarToast('✅ Animal guardado en el inventario');
      _irA(2); // Ir a la Lista
    } catch (e) {
      _mostrarToast('❌ Error: $e', esError: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _mostrarToast(String msg, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        backgroundColor: esError ? FincaLaReinaApp.rojo : FincaLaReinaApp.verde,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // MODAL 1: VER DETALLES DEL ANIMAL (SOLO LECTURA)
  // Aquí es donde se muestra TODO: Vendedor, Arete largo, etc.
  // ══════════════════════════════════════════════════════════
  void _mostrarDetallesAnimal(GanadoModel g) {
    final valorTotal = g.valorTotal ?? (g.pesoKg * g.precioKilo);
    final fotoBytes = _decodificarFoto(g.foto);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FincaLaReinaApp.negro3,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
      ),
      builder: (ctx) {
        return SafeArea(
          bottom: true,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              20 + MediaQuery.of(ctx).padding.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: FincaLaReinaApp.gris2,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Cabecera Ficha
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: FincaLaReinaApp.negro,
                              border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              g.numeroAnimal != null && g.numeroAnimal!.isNotEmpty
                                  ? 'NÚM. #${g.numeroAnimal}'
                                  : 'ARETE: ${g.numeroArete}',
                              style: const TextStyle(
                                color: FincaLaReinaApp.oro,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            g.tipoRaza.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta Monto Grande
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: FincaLaReinaApp.oroTenue,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'MONTO TOTAL',
                              style: TextStyle(
                                color: FincaLaReinaApp.oro,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              'Peso × Precio por Kilo',
                              style: TextStyle(color: FincaLaReinaApp.gris1, fontSize: 11),
                            ),
                          ],
                        ),
                        Text(
                          '₡${formatMonto(valorTotal)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Foto del animal si existe
                  if (fotoBytes != null) ...[
                    GestureDetector(
                      onTap: () => _verFotoCompleta(fotoBytes),
                      child: Container(
                        height: 210,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(fotoBytes, fit: BoxFit.cover),
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.zoom_in, color: FincaLaReinaApp.oro, size: 15),
                                      SizedBox(width: 4),
                                      Text('Tocar para ampliar', style: TextStyle(color: Colors.white, fontSize: 11)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  _itemDetalle(
                    icono: Icons.tag,
                    titulo: '1. NÚM. DE ANIMAL (LOTE SUBASTA)',
                    valor: g.numeroAnimal != null && g.numeroAnimal!.isNotEmpty
                        ? '#${g.numeroAnimal}'
                        : 'Sin número',
                  ),
                  _itemDetalle(
                    icono: Icons.category,
                    titulo: '2. TIPO DE ANIMAL',
                    valor: g.tipoRaza.toUpperCase(),
                  ),
                  _itemDetalle(
                    icono: Icons.palette,
                    titulo: '3. COLOR',
                    valor: g.color.toUpperCase(),
                  ),
                  _itemDetalle(
                    icono: Icons.person_pin,
                    titulo: '4. VENDEDOR (CÓDIGO)',
                    valor: g.vendedor != null && g.vendedor!.isNotEmpty
                        ? g.vendedor!
                        : 'No registrado',
                  ),
                  _itemDetalle(
                    icono: Icons.scale,
                    titulo: '5. PESO',
                    valor: '${formatMonto(g.pesoKg)} Kg',
                  ),
                  _itemDetalle(
                    icono: Icons.payments,
                    titulo: '6. PRECIO POR KG',
                    valor: '₡${formatMonto(g.precioKilo)} / Kg',
                  ),
                  _itemDetalle(
                    icono: Icons.qr_code,
                    titulo: 'NÚMERO DE ARETE / TRAZABILIDAD (SENASA)',
                    valor: g.numeroArete,
                  ),
                  if (g.nombre != null && g.nombre!.isNotEmpty)
                    _itemDetalle(
                      icono: Icons.badge,
                      titulo: 'NOMBRE DEL ANIMAL',
                      valor: g.nombre!,
                    ),
                  if (g.numeroFactura != null && g.numeroFactura!.isNotEmpty)
                    _itemDetalle(
                      icono: Icons.receipt,
                      titulo: 'N° FACTURA / SUBASTA',
                      valor: g.numeroFactura!,
                    ),
                  if (g.observaciones != null && g.observaciones!.isNotEmpty)
                    _itemDetalle(
                      icono: Icons.notes,
                      titulo: 'OBSERVACIONES (ARETE LARGO / NOTAS)',
                      valor: g.observaciones!,
                    ),
                  if (g.fechaRegistro != null && g.fechaRegistro!.isNotEmpty)
                    _itemDetalle(
                      icono: Icons.calendar_today,
                      titulo: 'FECHA DE REGISTRO',
                      valor: g.fechaRegistro!.split('T').first,
                    ),

                  const SizedBox(height: 24),

                  // Botones de acción
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FincaLaReinaApp.oro,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _abrirModalEdicion(g);
                          },
                          icon: const Icon(Icons.edit, color: Colors.black, size: 20),
                          label: const Text(
                            'MODO EDICIÓN',
                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: FincaLaReinaApp.rojo, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _eliminarRegistro(g);
                          },
                          icon: const Icon(Icons.delete_outline, color: FincaLaReinaApp.rojo, size: 20),
                          label: const Text(
                            'ELIMINAR',
                            style: TextStyle(color: FincaLaReinaApp.rojo, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _itemDetalle({
    required IconData icono,
    required String titulo,
    required String valor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: FincaLaReinaApp.negro4,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: FincaLaReinaApp.negro5),
      ),
      child: Row(
        children: [
          Icon(icono, color: FincaLaReinaApp.oro, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: FincaLaReinaApp.gris1,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // MODAL 2: MODO EDICIÓN COMPLETO
  // Con COMBOBOXES limpios y PADDING TOTAL abajo para que el
  // botón GUARDAR nunca quede tapado por los botones del móvil
  // ══════════════════════════════════════════════════════════
  void _abrirModalEdicion(GanadoModel g) {
    final numAnimalE = TextEditingController(text: g.numeroAnimal ?? '');
    final areteE = TextEditingController(text: g.numeroArete);
    final vendE = TextEditingController(text: g.vendedor ?? '');
    final factE = TextEditingController(text: g.numeroFactura ?? '');
    final nombreE = TextEditingController(text: g.nombre ?? '');
    String tipoSeleccionado = kTiposSubasta.contains(g.tipoRaza.toUpperCase())
        ? g.tipoRaza.toUpperCase()
        : kTiposSubasta.first;
    String colorSeleccionado = kColoresSubasta.contains(g.color.toUpperCase())
        ? g.color.toUpperCase()
        : kColoresSubasta.first;
    final pesoE = TextEditingController(text: g.pesoKg.toString());
    final precioE = TextEditingController(text: g.precioKilo.toString());
    final obsE = TextEditingController(text: g.observaciones ?? '');
    String? fotoE = g.foto;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FincaLaReinaApp.negro3,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final p = double.tryParse(pesoE.text) ?? 0.0;
            final k = double.tryParse(precioE.text) ?? 0.0;
            final valorE = p * k;
            final insetsTeclado = MediaQuery.of(ctx).viewInsets.bottom;
            final insetsSistema = MediaQuery.of(ctx).padding.bottom;

            return SafeArea(
              bottom: true,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.90,
                ),
                padding: EdgeInsets.only(
                  bottom: insetsTeclado,
                  left: 20,
                  right: 20,
                  top: 18,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(color: FincaLaReinaApp.gris2, borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '✏️ Editar Animal #${g.numeroAnimal ?? g.numeroArete}',
                            style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: Colors.white70)),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _campoTextoMovil(label: 'NÚM. ANIMAL', controller: numAnimalE, hint: 'Ej. 352'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 3,
                            child: _campoTextoMovil(label: 'ARETE / TRAZABILIDAD', controller: areteE, hint: 'Ej. A-1234'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // COMBOBOX TIPO DE ANIMAL (Sin botones redundantes abajo)
                      _comboboxMovil(
                        label: 'TIPO DE ANIMAL',
                        valorActual: tipoSeleccionado,
                        opciones: kTiposSubasta,
                        icono: Icons.category_rounded,
                        onChanged: (val) {
                          if (val != null) setModalState(() => tipoSeleccionado = val);
                        },
                      ),
                      const SizedBox(height: 14),

                      // COMBOBOX COLOR (Sin botones redundantes abajo)
                      _comboboxMovil(
                        label: 'COLOR DEL ANIMAL',
                        valorActual: colorSeleccionado,
                        opciones: kColoresSubasta,
                        icono: Icons.palette,
                        onChanged: (val) {
                          if (val != null) setModalState(() => colorSeleccionado = val);
                        },
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: _campoTextoMovil(
                              label: 'PESO (KG)',
                              controller: pesoE,
                              esNumero: true,
                              onChanged: (_) => setModalState(() {}),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _campoTextoMovil(
                              label: 'PRECIO / KG (₡)',
                              controller: precioE,
                              esNumero: true,
                              onChanged: (_) => setModalState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: FincaLaReinaApp.oroTenue,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: FincaLaReinaApp.oro2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('MONTO TOTAL:', style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 13, fontWeight: FontWeight.bold)),
                            Text('₡${formatMonto(valorE)}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(child: _campoTextoMovil(label: 'VENDEDOR', controller: vendE, hint: 'Ej. 1817')),
                          const SizedBox(width: 10),
                          Expanded(child: _campoTextoMovil(label: 'FACTURA / SUB', controller: factE, hint: 'Ej. 146170')),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _campoTextoMovil(label: 'OBSERVACIONES (ARETE OFICIAL / NOTAS)', controller: obsE, maxLines: 2),
                      const SizedBox(height: 16),

                      // Selector de Foto en Edición
                      _cajaSelectorFoto(
                        fotoBase64: fotoE,
                        onCambiarFoto: (nuevaFoto) => setModalState(() => fotoE = nuevaFoto),
                      ),
                      const SizedBox(height: 24),

                      // BOTÓN GUARDAR CAMBIOS
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FincaLaReinaApp.oro,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                          ),
                          onPressed: () async {
                            final act = GanadoModel(
                              id: g.id,
                              numeroArete: areteE.text.trim(),
                              numeroAnimal: numAnimalE.text.trim().isEmpty ? null : numAnimalE.text.trim(),
                              vendedor: vendE.text.trim().isEmpty ? null : vendE.text.trim(),
                              numeroFactura: factE.text.trim().isEmpty ? null : factE.text.trim(),
                              nombre: nombreE.text.trim().isEmpty ? null : nombreE.text.trim(),
                              tipoRaza: tipoSeleccionado,
                              color: colorSeleccionado,
                              pesoKg: double.tryParse(pesoE.text) ?? g.pesoKg,
                              precioKilo: double.tryParse(precioE.text) ?? g.precioKilo,
                              observaciones: obsE.text.trim().isEmpty ? null : obsE.text.trim(),
                              foto: fotoE,
                            );
                            try {
                              await ApiService.actualizarGanado(g.id!, act);
                              Navigator.pop(ctx);
                              _mostrarToast('✅ Registro actualizado con éxito');
                              _cargarDatos();
                            } catch (e) {
                              _mostrarToast('❌ Error: $e', esError: true);
                            }
                          },
                          icon: const Icon(Icons.check, color: Colors.black, size: 22),
                          label: const Text('GUARDAR CAMBIOS', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ),

                      // ESPACIO DE SEGURIDAD PARA QUE LOS BOTONES DEL MÓVIL NUNCA LO TAPEN
                      SizedBox(height: 40 + insetsSistema),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _eliminarRegistro(GanadoModel g) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FincaLaReinaApp.negro3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: FincaLaReinaApp.rojo)),
        title: const Text('Eliminar Animal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          '¿Eliminar el animal #${g.numeroAnimal ?? g.numeroArete} (${g.tipoRaza} ${g.color})?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: FincaLaReinaApp.rojo),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (conf == true && g.id != null) {
      try {
        await ApiService.eliminarGanado(g.id!);
        _mostrarToast('🗑️ Animal eliminado');
        _cargarDatos();
      } catch (e) {
        _mostrarToast('Error al eliminar: $e', esError: true);
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // APP BAR
  // ══════════════════════════════════════════════════════════
  PreferredSizeWidget _construirAppBarMovil() {
    return AppBar(
      backgroundColor: FincaLaReinaApp.negro,
      elevation: 4,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1.5),
        child: Divider(color: FincaLaReinaApp.oro, height: 1.5, thickness: 1.5),
      ),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/logo.jpg',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.pets, color: FincaLaReinaApp.oro),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'FINCA LA REINA',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              Text(
                'SISTEMA DE GANADO',
                style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.2),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: FincaLaReinaApp.negro4,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _error == null ? FincaLaReinaApp.verde : FincaLaReinaApp.rojo, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _error == null ? FincaLaReinaApp.verde : FincaLaReinaApp.rojo,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                _error == null ? 'Nube 24/7' : 'Reconectar',
                style: TextStyle(color: _error == null ? FincaLaReinaApp.verde : FincaLaReinaApp.rojo, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Actualizar',
          onPressed: _cargarDatos,
          icon: const Icon(Icons.refresh, color: FincaLaReinaApp.oro, size: 22),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 0: INICIO (HOME)
  // ══════════════════════════════════════════════════════════
  Widget _vistaInicio() {
    return RefreshIndicator(
      onRefresh: _cargarDatos,
      color: FincaLaReinaApp.oro,
      backgroundColor: FincaLaReinaApp.negro3,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 160),
        child: Column(
          children: [
            Center(
              child: Container(
                width: 135,
                height: 135,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: FincaLaReinaApp.oro, width: 2.5),
                  boxShadow: [
                    BoxShadow(color: FincaLaReinaApp.oro.withValues(alpha: 0.18), blurRadius: 28, spreadRadius: 4),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/logo.jpg',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.pets, size: 60, color: FincaLaReinaApp.oro),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'FINCA LA REINA',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 4),
            ),
            const SizedBox(height: 4),
            const Text(
              'CONTROL Y REGISTRO DE GANADO',
              style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _tarjetaMetrica(titulo: 'ANIMALES', valor: _cargando ? '...' : _ganado.length.toString(), icono: Icons.pets),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tarjetaMetrica(titulo: 'KILOS TOTALES', valor: _cargando ? '...' : '${formatMonto(_totalKilos)} kg', icono: Icons.scale),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _tarjetaMetrica(titulo: 'PROM. KILOS', valor: _cargando ? '...' : '${formatMonto(_promedioKilos)} kg', icono: Icons.balance),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tarjetaMetrica(titulo: 'PROM. ₡ / KG', valor: _cargando ? '...' : '₡${formatMonto(_promedioPrecioKilo)}', icono: Icons.price_change),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _tarjetaMetrica(
              titulo: 'VALOR TOTAL DEL GANADO',
              valor: _cargando ? '...' : '₡${formatMonto(_totalValor)}',
              icono: Icons.monetization_on,
              destacada: true,
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => _irA(1),
                icon: const Icon(Icons.add_circle, color: Colors.black, size: 24),
                label: const Text('REGISTRAR NUEVO ANIMAL', style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: ElevatedButton.styleFrom(backgroundColor: FincaLaReinaApp.oro, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 6),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () => _irA(2),
                icon: const Icon(Icons.format_list_bulleted, color: FincaLaReinaApp.oro, size: 22),
                label: Text('VER LISTA COMPLETA (${_ganado.length})', style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: FincaLaReinaApp.oro, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaMetrica({required String titulo, required String valor, required IconData icono, bool destacada = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: destacada ? FincaLaReinaApp.oroTenue : FincaLaReinaApp.negro3,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: destacada ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5, width: destacada ? 1.5 : 1),
      ),
      child: Column(
        children: [
          Icon(icono, color: FincaLaReinaApp.oro, size: 24),
          const SizedBox(height: 8),
          Text(valor, style: TextStyle(color: destacada ? FincaLaReinaApp.oro : Colors.white, fontSize: destacada ? 22 : 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(titulo, style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 1: FORMULARIO REGISTRAR
  // Con COMBOBOXES limpios (sin botones redundantes abajo)
  // Y PADDING AMPLIO abajo para que los botones de Android nunca tapen el botón
  // ══════════════════════════════════════════════════════════
  Widget _vistaRegistrar() {
    final insetsSistema = MediaQuery.of(context).padding.bottom;

    return SingleChildScrollView(
      // PADDING AMPLIO ABAJO: 220 px de espacio para que nunca se tape por los botones de navegación
      padding: EdgeInsets.fromLTRB(20, 20, 20, 220 + insetsSistema),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: FincaLaReinaApp.oroTenue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: FincaLaReinaApp.oro2),
              ),
              child: Row(
                children: const [
                  Icon(Icons.receipt_long, color: FincaLaReinaApp.oro, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Registro de Ganado / Subasta',
                    style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // FILA 1: Núm. de Animal (Lote) y Arete
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _campoTextoMovil(
                    label: 'NÚM. ANIMAL (LOTE)',
                    controller: _numAnimalCtrl,
                    hint: 'Ej. 352, 470...',
                    icono: Icons.numbers,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: _campoTextoMovil(
                    label: 'NÚM. DE ARETE *',
                    controller: _areteCtrl,
                    hint: 'Ej. A-1234, 052...',
                    icono: Icons.tag,
                    validador: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el arete' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // FILA 2: COMBOBOX TIPO DE ANIMAL (SIN BOTONES REDUNDANTES ABAJO)
            _comboboxMovil(
              label: 'TIPO DE ANIMAL *',
              valorActual: _razaCtrl.text.isNotEmpty && kTiposSubasta.contains(_razaCtrl.text.toUpperCase())
                  ? _razaCtrl.text.toUpperCase()
                  : kTiposSubasta.first,
              opciones: kTiposSubasta,
              icono: Icons.category_rounded,
              onChanged: (val) {
                if (val != null) setState(() => _razaCtrl.text = val);
              },
            ),
            const SizedBox(height: 16),

            // FILA 3: COMBOBOX COLOR DEL ANIMAL (SIN BOTONES REDUNDANTES ABAJO)
            _comboboxMovil(
              label: 'COLOR DEL ANIMAL *',
              valorActual: _colorCtrl.text.isNotEmpty && kColoresSubasta.contains(_colorCtrl.text.toUpperCase())
                  ? _colorCtrl.text.toUpperCase()
                  : kColoresSubasta.first,
              opciones: kColoresSubasta,
              icono: Icons.palette,
              onChanged: (val) {
                if (val != null) setState(() => _colorCtrl.text = val);
              },
            ),
            const SizedBox(height: 16),

            // FILA 4: PESO Y PRECIO
            Row(
              children: [
                Expanded(
                  child: _campoTextoMovil(
                    label: 'PESO (KG) *',
                    controller: _pesoCtrl,
                    hint: 'Ej. 150.00',
                    icono: Icons.scale,
                    esNumero: true,
                    onChanged: (_) => setState(() {}),
                    validador: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _campoTextoMovil(
                    label: 'PRECIO / KG (₡) *',
                    controller: _precioCtrl,
                    hint: 'Ej. 700 o 1090',
                    icono: Icons.payments,
                    esNumero: true,
                    onChanged: (_) => setState(() {}),
                    validador: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Inválido';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // BANNER TOTAL CALCULADO
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: FincaLaReinaApp.oroTenue,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('MONTO TOTAL CALCULADO', style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      Text('Peso × Precio por Kilo', style: TextStyle(color: FincaLaReinaApp.gris1, fontSize: 11)),
                    ],
                  ),
                  Text('₡${formatMonto(_formValorCalculado)}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // FILA 5: VENDEDOR Y FACTURA
            Row(
              children: [
                Expanded(
                  child: _campoTextoMovil(
                    label: 'CÓD. VENDEDOR (OPCIONAL)',
                    controller: _vendedorCtrl,
                    hint: 'Ej. 1817, 1799...',
                    icono: Icons.person_pin,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _campoTextoMovil(
                    label: 'N° FACTURA / SUBASTA',
                    controller: _facturaCtrl,
                    hint: 'Ej. 146170 / UPZA',
                    icono: Icons.description,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _campoTextoMovil(
              label: 'NOMBRE DEL ANIMAL (OPCIONAL)',
              controller: _nombreCtrl,
              hint: 'Ej. Morocha, Patacón...',
              icono: Icons.badge,
            ),
            const SizedBox(height: 16),

            _campoTextoMovil(
              label: 'OBSERVACIONES (ARETE OFICIAL / SENASA / SINAG)',
              controller: _obsCtrl,
              hint: 'Ej. Arete 188001805723 EH0248766...',
              icono: Icons.notes,
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // FOTO DEL ANIMAL (CÁMARA O GALERÍA)
            _cajaSelectorFoto(
              fotoBase64: _fotoBase64,
              onCambiarFoto: (nuevaFoto) => setState(() => _fotoBase64 = nuevaFoto),
            ),
            const SizedBox(height: 32),

            // BOTÓN GRANDE REGISTRAR
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _guardando ? null : _guardarNuevo,
                icon: _guardando
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Icon(Icons.check_circle_rounded, color: Colors.black, size: 26),
                label: Text(
                  _guardando ? 'GUARDANDO EN LA NUBE...' : 'REGISTRAR ANIMAL',
                  style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FincaLaReinaApp.oro,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 6,
                ),
              ),
            ),

            // ESPACIO EXTRA PARA QUE NUNCA QUEDE CORTADO
            SizedBox(height: 140 + insetsSistema),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // HELPER COMBOBOX MÓVIL ELEGANTE
  // ══════════════════════════════════════════════════════════
  Widget _comboboxMovil({
    required String label,
    required String valorActual,
    required List<String> opciones,
    required IconData icono,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: opciones.contains(valorActual) ? valorActual : opciones.first,
          dropdownColor: FincaLaReinaApp.negro3,
          icon: const Icon(Icons.arrow_drop_down, color: FincaLaReinaApp.oro, size: 26),
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            prefixIcon: Icon(icono, color: FincaLaReinaApp.oro, size: 20),
            filled: true,
            fillColor: FincaLaReinaApp.negro3,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: FincaLaReinaApp.negro5)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: FincaLaReinaApp.oro, width: 1.5)),
          ),
          items: opciones.map((opt) {
            return DropdownMenuItem<String>(
              value: opt,
              child: Text(opt, style: const TextStyle(color: Colors.white, fontSize: 15)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 2: INVENTARIO EN LISTA (ORDEN EXACTO DE LA FACTURA)
  // ══════════════════════════════════════════════════════════
  Widget _vistaInventario() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          color: FincaLaReinaApp.negro,
          child: Column(
            children: [
              TextField(
                controller: _busquedaCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar por arete, núm, tipo, color, vendedor...',
                  hintStyle: const TextStyle(color: FincaLaReinaApp.gris2, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: FincaLaReinaApp.oro),
                  suffixIcon: _filtroBusqueda.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear, color: Colors.grey, size: 20), onPressed: () => _busquedaCtrl.clear())
                      : null,
                  filled: true,
                  fillColor: FincaLaReinaApp.negro4,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),

              // Barra de totales compacta estilo factura UPZA
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: FincaLaReinaApp.negro3,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: FincaLaReinaApp.negro5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_ganadoFiltrado.length} de ${_ganado.length} animales',
                      style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Total: ${formatMonto(_totalKilos)} kg',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '₡${formatMonto(_totalValor)}',
                      style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.touch_app, color: FincaLaReinaApp.oro, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Toca cualquier fila para ver la ficha completa',
                    style: TextStyle(color: FincaLaReinaApp.gris2, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),

        // LISTA CONTINUA INDUCTIVA (ORDEN EXACTO DE LA FACTURA)
        Expanded(
          child: _cargando
              ? const Center(child: CircularProgressIndicator(color: FincaLaReinaApp.oro))
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wifi_off, color: FincaLaReinaApp.rojo, size: 54),
                            const SizedBox(height: 12),
                            const Text('No se pudo conectar a la nube', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 12)),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _cargarDatos,
                              icon: const Icon(Icons.refresh, color: Colors.black),
                              label: const Text('Reintentar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(backgroundColor: FincaLaReinaApp.oro),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _ganadoFiltrado.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.receipt_long, color: FincaLaReinaApp.gris2, size: 54),
                              const SizedBox(height: 12),
                              Text(
                                _ganado.isEmpty ? 'No hay ganado registrado todavía.' : 'No hay resultados para "$_filtroBusqueda"',
                                style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 14),
                              ),
                              if (_ganado.isEmpty) ...[
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () => _irA(1),
                                  icon: const Icon(Icons.add, color: Colors.black),
                                  label: const Text('Registrar Primer Animal', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(backgroundColor: FincaLaReinaApp.oro),
                                ),
                              ],
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _cargarDatos,
                          color: FincaLaReinaApp.oro,
                          backgroundColor: FincaLaReinaApp.negro3,
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(0, 4, 0, 140),
                            itemCount: _ganadoFiltrado.length,
                            separatorBuilder: (context, index) => const Divider(
                              color: FincaLaReinaApp.negro5,
                              height: 1,
                              thickness: 1,
                            ),
                            itemBuilder: (context, index) {
                              final g = _ganadoFiltrado[index];
                              return _filaListaGanado(g, index);
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // FILA INDUCTIVA CON DATOS EN EL ORDEN DE LA FACTURA
  // ORDEN FACTURA: 1. Núm. | 2. Tipo | 3. Color | 4. Peso | 5. Precio | 6. Monto
  // (El vendedor NO se muestra aquí para que no choque; va en 'Ver más')
  // ══════════════════════════════════════════════════════════
  Widget _filaListaGanado(GanadoModel g, int index) {
    final valorTotal = g.valorTotal ?? (g.pesoKg * g.precioKilo);
    final numeroMostrar = (g.numeroAnimal != null && g.numeroAnimal!.isNotEmpty)
        ? '#${g.numeroAnimal}'
        : g.numeroArete;

    return InkWell(
      // Al tocar la fila abre el modo VER DETALLES (no edición por defecto)
      onTap: () => _mostrarDetallesAnimal(g),
      child: Container(
        color: index % 2 == 0 ? FincaLaReinaApp.negro2 : FincaLaReinaApp.negro3,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. NÚM. O ARETE (Badge que se ajusta a lo que mida, sin cortarse)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: FincaLaReinaApp.negro,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: FincaLaReinaApp.oro, width: 1.3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'NÚM',
                    style: TextStyle(color: FincaLaReinaApp.gris2, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    numeroMostrar,
                    style: const TextStyle(color: FincaLaReinaApp.oro, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // 2. TIPO + COLOR + PESO × PRECIO (Limpio, sin vendedor para no saturar)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Línea 1: [TIPO]  •  [COLOR]
                  Row(
                    children: [
                      Text(
                        g.tipoRaza.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.5),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '•  ${g.color.toUpperCase()}',
                        style: const TextStyle(color: FincaLaReinaApp.oro2, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),

                  // Línea 2: [PESO KG]  ×  [PRECIO / KG]
                  Text(
                    '${formatMonto(g.pesoKg)} Kg   ×   ₡${formatMonto(g.precioKilo)} / Kg',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // 3. MONTO TOTAL (Con formato de miles) + Botón Editar Directo
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('MONTO', style: TextStyle(color: FincaLaReinaApp.gris2, fontSize: 9.5, fontWeight: FontWeight.bold)),
                    Text(
                      '₡${formatMonto(valorTotal)}',
                      style: const TextStyle(color: FincaLaReinaApp.oro, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(width: 10),

                // Botón específico para abrir MODO EDICIÓN
                InkWell(
                  onTap: () => _abrirModalEdicion(g),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: FincaLaReinaApp.negro4,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: FincaLaReinaApp.negro5),
                    ),
                    child: const Icon(Icons.edit, color: FincaLaReinaApp.oro, size: 17),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // WIDGET SELECTOR DE FOTO (CÁMARA O GALERÍA)
  // ══════════════════════════════════════════════════════════
  Widget _cajaSelectorFoto({
    required String? fotoBase64,
    required void Function(String?) onCambiarFoto,
  }) {
    final bytes = _decodificarFoto(fotoBase64);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FOTO DEL ANIMAL (OPCIONAL)',
          style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: FincaLaReinaApp.negro3,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: bytes != null ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5),
          ),
          child: Column(
            children: [
              if (bytes != null) ...[
                GestureDetector(
                  onTap: () => _verFotoCompleta(bytes),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      bytes,
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _tomarOSeleccionarFoto(
                        ImageSource.camera,
                        onResult: onCambiarFoto,
                      ),
                      icon: const Icon(Icons.camera_alt, color: FincaLaReinaApp.oro, size: 20),
                      label: const Text('Cámara', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: FincaLaReinaApp.oro2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _tomarOSeleccionarFoto(
                        ImageSource.gallery,
                        onResult: onCambiarFoto,
                      ),
                      icon: const Icon(Icons.photo_library, color: FincaLaReinaApp.oro, size: 20),
                      label: const Text('Galería', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: FincaLaReinaApp.oro2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              if (bytes != null) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => onCambiarFoto(null),
                  icon: const Icon(Icons.delete_outline, color: FincaLaReinaApp.rojo, size: 18),
                  label: const Text('Quitar foto', style: TextStyle(color: FincaLaReinaApp.rojo, fontSize: 13)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // HELPER CAMPO DE TEXTO MÓVIL
  // ══════════════════════════════════════════════════════════
  Widget _campoTextoMovil({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icono,
    bool esNumero = false,
    int maxLines = 1,
    void Function(String)? onChanged,
    String? Function(String?)? validador,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: esNumero ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
          onChanged: onChanged,
          validator: validador,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: FincaLaReinaApp.gris2, fontSize: 14),
            prefixIcon: icono != null ? Icon(icono, color: FincaLaReinaApp.oro, size: 20) : null,
            filled: true,
            fillColor: FincaLaReinaApp.negro3,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: FincaLaReinaApp.negro5)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: FincaLaReinaApp.oro, width: 1.5)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: FincaLaReinaApp.rojo)),
            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: FincaLaReinaApp.rojo, width: 1.5)),
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // SCAFFOLD CON BOTONES INFERIORES NATIVOS
  // ══════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _construirAppBarMovil(),
      body: IndexedStack(
        index: _vistaActual,
        children: [
          _vistaInicio(),
          _vistaRegistrar(),
          _vistaInventario(),
        ],
      ),

      // Botón flotante central con el símbolo "+" para Registrar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        width: 66,
        height: 66,
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: FincaLaReinaApp.oro.withValues(alpha: 0.4),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _irA(1),
          backgroundColor: FincaLaReinaApp.oro,
          shape: const CircleBorder(),
          elevation: 6,
          tooltip: 'Registrar Ganado',
          child: const Icon(
            Icons.add_rounded,
            color: Colors.black,
            size: 38,
          ),
        ),
      ),

      // Barra inferior protegida con SafeArea
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          color: FincaLaReinaApp.negro,
          elevation: 12,
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Botón Izquierda: 🏠 Casa / Inicio
              InkWell(
                onTap: () => _irA(0),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _vistaActual == 0 ? Icons.home_rounded : Icons.home_outlined,
                        color: _vistaActual == 0 ? FincaLaReinaApp.oro : FincaLaReinaApp.gris1,
                        size: 26,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Inicio',
                        style: TextStyle(
                          color: _vistaActual == 0 ? FincaLaReinaApp.oro : FincaLaReinaApp.gris1,
                          fontSize: 11,
                          fontWeight: _vistaActual == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 48),

              // Botón Derecha: 📋 Lista de Animales
              InkWell(
                onTap: () => _irA(2),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _vistaActual == 2 ? Icons.format_list_bulleted : Icons.list_alt,
                        color: _vistaActual == 2 ? FincaLaReinaApp.oro : FincaLaReinaApp.gris1,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lista',
                        style: TextStyle(
                          color: _vistaActual == 2 ? FincaLaReinaApp.oro : FincaLaReinaApp.gris1,
                          fontSize: 11,
                          fontWeight: _vistaActual == 2 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
