import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const FincaLaReinaApp());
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
  final _razaCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _pesoCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  bool _guardando = false;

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

  // ══════════════════════════════════════════════════════════
  // SELECTOR MÓVIL TÁCTIL (SIN TECLADO)
  // ══════════════════════════════════════════════════════════
  void _abrirSelectorTipo({required TextEditingController targetCtrl}) {
    FocusScope.of(context).unfocus();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FincaLaReinaApp.negro3,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
      ),
      builder: (ctx) {
        String filtroInterno = '';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final listaFiltrada = kTiposSubasta.where((t) {
              if (filtroInterno.isEmpty) return true;
              return t.toLowerCase().contains(filtroInterno.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Seleccionar Tipo de Animal',
                        style: TextStyle(
                          color: FincaLaReinaApp.oro,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (val) => setSheetState(() => filtroInterno = val),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Buscar tipo o raza...',
                      hintStyle: const TextStyle(color: FincaLaReinaApp.gris2, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: FincaLaReinaApp.oro),
                      filled: true,
                      fillColor: FincaLaReinaApp.negro4,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.builder(
                      itemCount: listaFiltrada.length,
                      itemBuilder: (context, idx) {
                        final t = listaFiltrada[idx];
                        final sel = targetCtrl.text.toUpperCase() == t;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: sel ? FincaLaReinaApp.oroTenue : FincaLaReinaApp.negro4,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: sel ? FincaLaReinaApp.oro : Colors.transparent),
                          ),
                          child: ListTile(
                            dense: true,
                            title: Text(
                              t,
                              style: TextStyle(
                                color: sel ? FincaLaReinaApp.oro : Colors.white,
                                fontWeight: sel ? FontWeight.bold : FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            trailing: sel ? const Icon(Icons.check_circle, color: FincaLaReinaApp.oro) : null,
                            onTap: () {
                              setState(() => targetCtrl.text = t);
                              Navigator.pop(ctx);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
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
      );

      await ApiService.crearGanado(nuevo);

      _numAnimalCtrl.clear();
      _areteCtrl.clear();
      _vendedorCtrl.clear();
      _facturaCtrl.clear();
      _nombreCtrl.clear();
      _razaCtrl.clear();
      _colorCtrl.clear();
      _pesoCtrl.clear();
      _precioCtrl.clear();
      _obsCtrl.clear();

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
  // MODAL 1: VER DETALLES COMPLETOS DEL ANIMAL (SOLO LECTURA)
  // ══════════════════════════════════════════════════════════
  void _mostrarDetallesAnimal(GanadoModel g) {
    final valorTotal = g.valorTotal ?? (g.pesoKg * g.precioKilo);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FincaLaReinaApp.negro3,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
      ),
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tirador superior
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
                        '₡${valorTotal.toStringAsFixed(0)}',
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

                // Datos en orden estricto de la factura de subasta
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
                      : 'No especificado',
                ),
                _itemDetalle(
                  icono: Icons.scale,
                  titulo: '5. PESO',
                  valor: '${g.pesoKg.toStringAsFixed(2)} Kg',
                ),
                _itemDetalle(
                  icono: Icons.payments,
                  titulo: '6. PRECIO POR KG',
                  valor: '₡${g.precioKilo.toStringAsFixed(0)} / Kg',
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

                // Botones de acción (Editar y Eliminar)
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
                const SizedBox(height: 10),
              ],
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
  // ══════════════════════════════════════════════════════════
  void _abrirModalEdicion(GanadoModel g) {
    final numAnimalE = TextEditingController(text: g.numeroAnimal ?? '');
    final areteE = TextEditingController(text: g.numeroArete);
    final vendE = TextEditingController(text: g.vendedor ?? '');
    final factE = TextEditingController(text: g.numeroFactura ?? '');
    final nombreE = TextEditingController(text: g.nombre ?? '');
    final tipoE = TextEditingController(text: g.tipoRaza);
    final colorE = TextEditingController(text: g.color);
    final pesoE = TextEditingController(text: g.pesoKg.toString());
    final precioE = TextEditingController(text: g.precioKilo.toString());
    final obsE = TextEditingController(text: g.observaciones ?? '');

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

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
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
                    const SizedBox(height: 10),

                    // Tipo
                    InkWell(
                      onTap: () {
                        _abrirSelectorTipo(targetCtrl: tipoE);
                        tipoE.addListener(() => setModalState(() {}));
                      },
                      child: IgnorePointer(
                        child: _campoTextoMovil(
                          label: 'TIPO DE ANIMAL (TOCA PARA ELEGIR)',
                          controller: tipoE,
                          icono: Icons.arrow_drop_down_circle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    _campoTextoMovil(label: 'COLOR', controller: colorE),
                    const SizedBox(height: 10),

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
                    const SizedBox(height: 10),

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
                          Text('₡${valorE.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(child: _campoTextoMovil(label: 'VENDEDOR', controller: vendE, hint: 'Ej. 1817')),
                        const SizedBox(width: 10),
                        Expanded(child: _campoTextoMovil(label: 'FACTURA / SUB', controller: factE, hint: 'Ej. 146170')),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _campoTextoMovil(label: 'OBSERVACIONES (ARETE OFICIAL / NOTAS)', controller: obsE, maxLines: 2),
                    const SizedBox(height: 18),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FincaLaReinaApp.oro,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        final act = GanadoModel(
                          id: g.id,
                          numeroArete: areteE.text.trim(),
                          numeroAnimal: numAnimalE.text.trim().isEmpty ? null : numAnimalE.text.trim(),
                          vendedor: vendE.text.trim().isEmpty ? null : vendE.text.trim(),
                          numeroFactura: factE.text.trim().isEmpty ? null : factE.text.trim(),
                          nombre: nombreE.text.trim().isEmpty ? null : nombreE.text.trim(),
                          tipoRaza: tipoE.text.trim().toUpperCase(),
                          color: colorE.text.trim().toUpperCase(),
                          pesoKg: double.tryParse(pesoE.text) ?? g.pesoKg,
                          precioKilo: double.tryParse(precioE.text) ?? g.precioKilo,
                          observaciones: obsE.text.trim().isEmpty ? null : obsE.text.trim(),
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
                      child: const Text('GUARDAR CAMBIOS', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                    const SizedBox(height: 25),
                  ],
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
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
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

            // Métricas
            Row(
              children: [
                Expanded(
                  child: _tarjetaMetrica(titulo: 'ANIMALES', valor: _cargando ? '...' : _ganado.length.toString(), icono: Icons.pets),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tarjetaMetrica(titulo: 'KILOS TOTALES', valor: _cargando ? '...' : '${_totalKilos.toStringAsFixed(0)} kg', icono: Icons.scale),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _tarjetaMetrica(titulo: 'PROM. KILOS', valor: _cargando ? '...' : '${_promedioKilos.toStringAsFixed(0)} kg', icono: Icons.balance),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tarjetaMetrica(titulo: 'PROM. ₡ / KG', valor: _cargando ? '...' : '₡${_promedioPrecioKilo.toStringAsFixed(0)}', icono: Icons.price_change),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _tarjetaMetrica(
              titulo: 'VALOR TOTAL DEL GANADO',
              valor: _cargando ? '...' : '₡${_totalValor.toStringAsFixed(0)}',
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
  // VISTA 1: FORMULARIO (ESPACIO EXTRA ABAJO)
  // ══════════════════════════════════════════════════════════
  Widget _vistaRegistrar() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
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

            // FILA 2: TIPO DE ANIMAL (SELECTOR TÁCTIL)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TIPO DE ANIMAL *', style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => _abrirSelectorTipo(targetCtrl: _razaCtrl),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: FincaLaReinaApp.negro3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _razaCtrl.text.isNotEmpty ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.category_rounded, color: FincaLaReinaApp.oro, size: 22),
                            const SizedBox(width: 12),
                            Text(
                              _razaCtrl.text.isEmpty ? 'Toca para elegir tipo (Ternera, Ternero, Repasto...)' : _razaCtrl.text,
                              style: TextStyle(
                                color: _razaCtrl.text.isEmpty ? FincaLaReinaApp.gris2 : Colors.white,
                                fontSize: 15,
                                fontWeight: _razaCtrl.text.isEmpty ? FontWeight.normal : FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_drop_down, color: FincaLaReinaApp.oro, size: 28),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['TERNERA', 'TERNERO', 'REPASTO', 'NOVILLO', 'TORETE', 'VACA', 'TORO'].map((tipo) {
                      final sel = _razaCtrl.text == tipo;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(tipo, style: const TextStyle(fontSize: 12)),
                          backgroundColor: sel ? FincaLaReinaApp.oro : FincaLaReinaApp.negro4,
                          labelStyle: TextStyle(color: sel ? Colors.black : Colors.white70, fontWeight: sel ? FontWeight.bold : FontWeight.normal),
                          side: BorderSide(color: sel ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5),
                          onPressed: () => setState(() => _razaCtrl.text = tipo),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // FILA 3: COLOR
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _campoTextoMovil(
                  label: 'COLOR DEL ANIMAL *',
                  controller: _colorCtrl,
                  hint: 'Ej. ROJO, NEGRO, BAYO, PINTO...',
                  icono: Icons.palette,
                  validador: (v) => (v == null || v.trim().isEmpty) ? 'Indica el color' : null,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: kColoresSubasta.map((c) {
                      final sel = _colorCtrl.text.toUpperCase() == c;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(c, style: const TextStyle(fontSize: 12)),
                          backgroundColor: sel ? FincaLaReinaApp.oro : FincaLaReinaApp.negro4,
                          labelStyle: TextStyle(color: sel ? Colors.black : Colors.white70, fontWeight: sel ? FontWeight.bold : FontWeight.normal),
                          side: BorderSide(color: sel ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5),
                          onPressed: () => setState(() => _colorCtrl.text = c),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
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
                  Text('₡${_formValorCalculado.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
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

            // Nombre opcional
            _campoTextoMovil(
              label: 'NOMBRE DEL ANIMAL (OPCIONAL)',
              controller: _nombreCtrl,
              hint: 'Ej. Morocha, Patacón...',
              icono: Icons.badge,
            ),
            const SizedBox(height: 16),

            // Observaciones
            _campoTextoMovil(
              label: 'OBSERVACIONES (ARETE OFICIAL / SENASA / SINAG)',
              controller: _obsCtrl,
              hint: 'Ej. Arete 188001805723 EH0248766...',
              icono: Icons.notes,
              maxLines: 2,
            ),
            const SizedBox(height: 28),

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

            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 2: INVENTARIO EN LISTA (ORDEN EXACTO DE LA FACTURA)
  // ══════════════════════════════════════════════════════════
  Widget _vistaInventario() {
    return Column(
      children: [
        // Encabezado de búsqueda y resumen estilo factura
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
                      'Total: ${_totalKilos.toStringAsFixed(0)} kg',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '₡${_totalValor.toStringAsFixed(0)}',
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
  // ORDEN FACTURA: 1. Núm. | 2. Tipo | 3. Color | 4. Vendedor | 5. Peso | 6. Precio | 7. Monto
  // ══════════════════════════════════════════════════════════
  Widget _filaListaGanado(GanadoModel g, int index) {
    final valorTotal = g.valorTotal ?? (g.pesoKg * g.precioKilo);
    final numeroMostrar = (g.numeroAnimal != null && g.numeroAnimal!.isNotEmpty)
        ? g.numeroAnimal!
        : g.numeroArete;

    return InkWell(
      // Al tocar la fila abre el modo VER DETALLES (no edición por defecto)
      onTap: () => _mostrarDetallesAnimal(g),
      child: Container(
        color: index % 2 == 0 ? FincaLaReinaApp.negro2 : FincaLaReinaApp.negro3,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. NÚM. (Placa dorada limpia)
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // 2. TIPO + 3. COLOR + 4. VENDEDOR + 5. PESO + 6. PRECIO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Línea 1: [TIPO] • [COLOR] • [VENDEDOR]
                  Row(
                    children: [
                      Text(
                        g.tipoRaza.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '•  ${g.color.toUpperCase()}',
                        style: const TextStyle(color: FincaLaReinaApp.oro2, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      if (g.vendedor != null && g.vendedor!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(
                          '•  Vend: ${g.vendedor}',
                          style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Línea 2: [PESO KG]  ×  [PRECIO / KG]
                  Text(
                    '${g.pesoKg.toStringAsFixed(0)} Kg   ×   ₡${g.precioKilo.toStringAsFixed(0)} / Kg',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // 7. MONTO TOTAL (Dorado destacado) + Botón Editar Directo
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('MONTO', style: TextStyle(color: FincaLaReinaApp.gris2, fontSize: 9.5, fontWeight: FontWeight.bold)),
                    Text(
                      '₡${valorTotal.toStringAsFixed(0)}',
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

      // Barra inferior con Inicio, (+) y Lista
      bottomNavigationBar: BottomAppBar(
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
    );
  }
}
