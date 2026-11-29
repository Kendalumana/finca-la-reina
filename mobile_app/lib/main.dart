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
  static const Color negro3 = Color(0xFF181818);
  static const Color negro4 = Color(0xFF242424);
  static const Color negro5 = Color(0xFF333333);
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

// Categorías rápidas y razas comunes de Costa Rica
const List<String> kCategoriasRapidas = [
  'Toro',
  'Vaca',
  'Novillo',
  'Torete',
  'Ternero',
  'Ternera',
  'Repasto',
];

const List<String> kRazasCostaRica = [
  'Brahman',
  'Brahman Comercial',
  'Nelore',
  'Gyr (Cebú)',
  'Guzerá',
  'Indubrasil',
  'Charolais',
  'Charbray',
  'Angus Negro',
  'Angus Rojo',
  'Brangus',
  'Simmental',
  'Santa Gertrudis',
  'Beefmaster',
  'Limousin',
  'Holstein',
  'Jersey',
  'Pardo Suizo',
  'Ayrshire',
  'Guernsey',
  'Girolando',
  'Normando',
  'Criollo Lechero Tropical',
  'Reyna',
  'Fleckvieh',
  'Mestizo',
  'Cruce Brahman-Holstein',
  'Cruce Brahman-Angus',
  'Cruce Brahman-Jersey',
];

const List<String> kColoresComunes = [
  'Negro',
  'Blanco',
  'Colorado',
  'Marrón',
  'Barcino',
  'Pinto',
  'Hosco',
  'Gris',
  'Sardo',
  'Amarillo',
];

class DashboardPrincipal extends StatefulWidget {
  const DashboardPrincipal({super.key});

  @override
  State<DashboardPrincipal> createState() => _DashboardPrincipalState();
}

class _DashboardPrincipalState extends State<DashboardPrincipal> {
  int _vistaActual = 0; // 0 = Inicio, 1 = Registrar, 2 = Inventario
  List<GanadoModel> _ganado = [];
  bool _cargando = true;
  String? _error;

  // Búsqueda en inventario
  final _busquedaCtrl = TextEditingController();
  String _filtroBusqueda = '';

  // Controladores Formulario
  final _formKey = GlobalKey<FormState>();
  final _areteCtrl = TextEditingController();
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
    _areteCtrl.dispose();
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

  double get _formValorCalculado {
    final p = double.tryParse(_pesoCtrl.text) ?? 0.0;
    final k = double.tryParse(_precioCtrl.text) ?? 0.0;
    return p * k;
  }

  List<GanadoModel> get _ganadoFiltrado {
    if (_filtroBusqueda.isEmpty) return _ganado;
    return _ganado.where((g) {
      final arete = g.numeroArete.toLowerCase();
      final nom = (g.nombre ?? '').toLowerCase();
      final raza = g.tipoRaza.toLowerCase();
      final col = g.color.toLowerCase();
      return arete.contains(_filtroBusqueda) ||
          nom.contains(_filtroBusqueda) ||
          raza.contains(_filtroBusqueda) ||
          col.contains(_filtroBusqueda);
    }).toList();
  }

  // ══════════════════════════════════════════════════════════
  // SELECTOR MÓVIL DE RAZA / CATEGORÍA (SIN TECLADO RARO)
  // ══════════════════════════════════════════════════════════
  void _abrirSelectorRaza({required TextEditingController targetCtrl}) {
    // Esconder teclado si estuviera abierto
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
            final razasFiltradas = kRazasCostaRica.where((r) {
              if (filtroInterno.isEmpty) return true;
              return r.toLowerCase().contains(filtroInterno.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.78,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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

                  // Título
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Seleccionar Categoría / Raza',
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

                  // Barra de filtro rápido
                  TextField(
                    onChanged: (val) => setSheetState(() => filtroInterno = val),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Buscar raza (ej. Brahman, Holstein)...',
                      hintStyle: const TextStyle(color: FincaLaReinaApp.gris2, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: FincaLaReinaApp.oro),
                      filled: true,
                      fillColor: FincaLaReinaApp.negro4,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Expanded(
                    child: ListView(
                      children: [
                        // Sección 1: Categorías Rápidas
                        if (filtroInterno.isEmpty) ...[
                          const Text(
                            'CATEGORÍAS COMUNES',
                            style: TextStyle(
                              color: FincaLaReinaApp.oro2,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: kCategoriasRapidas.map((cat) {
                              final seleccionada = targetCtrl.text == cat;
                              return ActionChip(
                                label: Text(cat),
                                labelStyle: TextStyle(
                                  color: seleccionada ? Colors.black : Colors.white,
                                  fontWeight: seleccionada ? FontWeight.bold : FontWeight.w600,
                                  fontSize: 14,
                                ),
                                backgroundColor: seleccionada
                                    ? FincaLaReinaApp.oro
                                    : FincaLaReinaApp.negro4,
                                side: BorderSide(
                                  color: seleccionada
                                      ? FincaLaReinaApp.oro
                                      : FincaLaReinaApp.negro5,
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                onPressed: () {
                                  setState(() => targetCtrl.text = cat);
                                  Navigator.pop(ctx);
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          const Divider(color: FincaLaReinaApp.negro5),
                          const SizedBox(height: 8),
                        ],

                        // Sección 2: Razas de Ganado
                        const Text(
                          'RAZAS DE COSTA RICA',
                          style: TextStyle(
                            color: FincaLaReinaApp.oro2,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),

                        ...razasFiltradas.map((raza) {
                          final seleccionada = targetCtrl.text == raza;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: seleccionada
                                  ? FincaLaReinaApp.oroTenue
                                  : FincaLaReinaApp.negro4,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: seleccionada
                                    ? FincaLaReinaApp.oro
                                    : Colors.transparent,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                raza,
                                style: TextStyle(
                                  color: seleccionada
                                      ? FincaLaReinaApp.oro
                                      : Colors.white,
                                  fontWeight: seleccionada
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  fontSize: 15,
                                ),
                              ),
                              trailing: seleccionada
                                  ? const Icon(Icons.check_circle, color: FincaLaReinaApp.oro)
                                  : const Icon(Icons.chevron_right, color: FincaLaReinaApp.gris2, size: 20),
                              onTap: () {
                                setState(() => targetCtrl.text = raza);
                                Navigator.pop(ctx);
                              },
                            ),
                          );
                        }),

                        const SizedBox(height: 12),
                        // Opción escribir personalizada
                        ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: FincaLaReinaApp.oro2, style: BorderStyle.solid),
                          ),
                          leading: const Icon(Icons.edit_note, color: FincaLaReinaApp.oro),
                          title: const Text(
                            '✏️ Escribir otra raza manualmente...',
                            style: TextStyle(color: FincaLaReinaApp.oro, fontWeight: FontWeight.bold),
                          ),
                          onTap: () async {
                            Navigator.pop(ctx);
                            _mostrarDialogoTextoManual(
                              titulo: 'Escribir Raza o Categoría',
                              controller: targetCtrl,
                            );
                          },
                        ),
                      ],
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

  void _mostrarDialogoTextoManual({
    required String titulo,
    required TextEditingController controller,
  }) {
    final customCtrl = TextEditingController(text: controller.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FincaLaReinaApp.negro3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: FincaLaReinaApp.oro),
        ),
        title: Text(titulo, style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 17)),
        content: TextField(
          controller: customCtrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Ej. Cruce Simmental-Gyr',
            hintStyle: const TextStyle(color: FincaLaReinaApp.gris2),
            filled: true,
            fillColor: FincaLaReinaApp.negro4,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: FincaLaReinaApp.oro),
            onPressed: () {
              if (customCtrl.text.trim().isNotEmpty) {
                setState(() => controller.text = customCtrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Aceptar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarNuevo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final nuevo = GanadoModel(
        numeroArete: _areteCtrl.text.trim(),
        nombre: _nombreCtrl.text.trim().isEmpty ? null : _nombreCtrl.text.trim(),
        tipoRaza: _razaCtrl.text.trim(),
        color: _colorCtrl.text.trim(),
        pesoKg: double.parse(_pesoCtrl.text.trim()),
        precioKilo: double.parse(_precioCtrl.text.trim()),
        observaciones: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
      );

      await ApiService.crearGanado(nuevo);

      _areteCtrl.clear();
      _nombreCtrl.clear();
      _razaCtrl.clear();
      _colorCtrl.clear();
      _pesoCtrl.clear();
      _precioCtrl.clear();
      _obsCtrl.clear();

      _mostrarToast('✅ Animal registrado exitosamente en la nube');
      _irA(2); // Ir al Inventario
    } catch (e) {
      _mostrarToast('❌ Error al guardar: $e', esError: true);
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
  // MODAL EDICIÓN RESPONSIVO
  // ══════════════════════════════════════════════════════════
  void _abrirModalEdicion(GanadoModel g) {
    final areteE = TextEditingController(text: g.numeroArete);
    final nombreE = TextEditingController(text: g.nombre ?? '');
    final razaE = TextEditingController(text: g.tipoRaza);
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
                        decoration: BoxDecoration(
                          color: FincaLaReinaApp.gris2,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '✏️ Editar Arete ${g.numeroArete}',
                          style: const TextStyle(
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
                    const SizedBox(height: 14),

                    _campoTextoMovil(label: 'NÚMERO DE ARETE', controller: areteE),
                    const SizedBox(height: 10),
                    _campoTextoMovil(label: 'NOMBRE DEL ANIMAL (OPCIONAL)', controller: nombreE),
                    const SizedBox(height: 10),

                    // Selector de Raza
                    InkWell(
                      onTap: () {
                        _abrirSelectorRaza(targetCtrl: razaE);
                        razaE.addListener(() => setModalState(() {}));
                      },
                      child: IgnorePointer(
                        child: _campoTextoMovil(
                          label: 'RAZA / CATEGORÍA (TOCA PARA ELEGIR)',
                          controller: razaE,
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

                    // Banner total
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
                          const Text('VALOR CALCULADO:', style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 13, fontWeight: FontWeight.bold)),
                          Text('₡${valorE.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    _campoTextoMovil(label: 'OBSERVACIONES', controller: obsE, maxLines: 2),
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
                          nombre: nombreE.text.trim().isEmpty ? null : nombreE.text.trim(),
                          tipoRaza: razaE.text.trim(),
                          color: colorE.text.trim(),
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
                      child: const Text(
                        'GUARDAR CAMBIOS',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                    const SizedBox(height: 20),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: FincaLaReinaApp.rojo),
        ),
        title: const Text('Eliminar Animal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          '¿Estás seguro de eliminar el animal con arete "${g.numeroArete}" (${g.nombre ?? g.tipoRaza})?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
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
  // HEADER MÓVIL ELEGANTE (SIN PESTAÑAS ARRIBA)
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
          // Logo redondo limpio
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/logo.jpg',
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Icon(Icons.pets, color: FincaLaReinaApp.oro),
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
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'SISTEMA DE GANADO',
                style: TextStyle(
                  color: FincaLaReinaApp.oro,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // Indicador de conexión en la nube
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: FincaLaReinaApp.negro4,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _error == null ? FincaLaReinaApp.verde : FincaLaReinaApp.rojo,
              width: 1,
            ),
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
                style: TextStyle(
                  color: _error == null ? FincaLaReinaApp.verde : FincaLaReinaApp.rojo,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Actualizar datos',
          onPressed: _cargarDatos,
          icon: const Icon(Icons.refresh, color: FincaLaReinaApp.oro, size: 22),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 0: INICIO (HOME MÓVIL)
  // ══════════════════════════════════════════════════════════
  Widget _vistaInicio() {
    return RefreshIndicator(
      onRefresh: _cargarDatos,
      color: FincaLaReinaApp.oro,
      backgroundColor: FincaLaReinaApp.negro3,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        child: Column(
          children: [
            // Logo grande circular centrado
            Center(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: FincaLaReinaApp.oro, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: FincaLaReinaApp.oro.withOpacity(0.18),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/logo.jpg',
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Icon(Icons.pets, size: 60, color: FincaLaReinaApp.oro),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'FINCA LA REINA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'CONTROL Y REGISTRO DE GANADO',
              style: TextStyle(
                color: FincaLaReinaApp.oro,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            // Estadísticas en tarjetas móviles
            Row(
              children: [
                Expanded(
                  child: _tarjetaMetrica(
                    titulo: 'ANIMALES',
                    valor: _cargando ? '...' : _ganado.length.toString(),
                    icono: Icons.pets,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tarjetaMetrica(
                    titulo: 'KILOS TOTALES',
                    valor: _cargando ? '...' : '${_totalKilos.toStringAsFixed(0)} kg',
                    icono: Icons.scale,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _tarjetaMetrica(
              titulo: 'VALOR TOTAL ESTIMADO',
              valor: _cargando ? '...' : '₡${_totalValor.toStringAsFixed(0)}',
              icono: Icons.monetization_on,
              destacada: true,
            ),
            const SizedBox(height: 28),

            // Acciones Rápidas
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => _irA(1),
                icon: const Icon(Icons.add_circle, color: Colors.black, size: 24),
                label: const Text(
                  'REGISTRAR NUEVO ANIMAL',
                  style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FincaLaReinaApp.oro,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 6,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () => _irA(2),
                icon: const Icon(Icons.inventory_2_rounded, color: FincaLaReinaApp.oro, size: 22),
                label: Text(
                  'VER INVENTARIO (${_ganado.length})',
                  style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaMetrica({
    required String titulo,
    required String valor,
    required IconData icono,
    bool destacada = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: destacada ? FincaLaReinaApp.oroTenue : FincaLaReinaApp.negro3,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: destacada ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5,
          width: destacada ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icono, color: FincaLaReinaApp.oro, size: 24),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              color: destacada ? FincaLaReinaApp.oro : Colors.white,
              fontSize: destacada ? 22 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            titulo,
            style: const TextStyle(
              color: FincaLaReinaApp.gris1,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 1: REGISTRAR GANADO (FORMULARIO MÓVIL TÁCTIL)
  // ══════════════════════════════════════════════════════════
  Widget _vistaRegistrar() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner encabezado formulario
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: FincaLaReinaApp.oroTenue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: FincaLaReinaApp.oro2),
              ),
              child: Row(
                children: const [
                  Icon(Icons.add_task, color: FincaLaReinaApp.oro, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Nuevo Areteo de Ganado',
                    style: TextStyle(
                      color: FincaLaReinaApp.oro,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Número de Arete
            _campoTextoMovil(
              label: 'NÚMERO DE ARETE *',
              controller: _areteCtrl,
              hint: 'Ej. A-1234, 052...',
              icono: Icons.tag,
              validador: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el número de arete' : null,
            ),
            const SizedBox(height: 16),

            // Nombre opcional
            _campoTextoMovil(
              label: 'NOMBRE DEL ANIMAL (OPCIONAL)',
              controller: _nombreCtrl,
              hint: 'Ej. Morocha, Patacón, La Pinta...',
              icono: Icons.badge,
            ),
            const SizedBox(height: 16),

            // RAZA / CATEGORÍA (SELECTOR TÁCTIL SIN TECLADO RARO)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RAZA O CATEGORÍA *',
                  style: TextStyle(
                    color: FincaLaReinaApp.oro,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => _abrirSelectorRaza(targetCtrl: _razaCtrl),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: FincaLaReinaApp.negro3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _razaCtrl.text.isNotEmpty
                            ? FincaLaReinaApp.oro
                            : FincaLaReinaApp.negro5,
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
                              _razaCtrl.text.isEmpty
                                  ? 'Toca aquí para seleccionar raza...'
                                  : _razaCtrl.text,
                              style: TextStyle(
                                color: _razaCtrl.text.isEmpty
                                    ? FincaLaReinaApp.gris2
                                    : Colors.white,
                                fontSize: 15,
                                fontWeight: _razaCtrl.text.isEmpty
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_drop_down, color: FincaLaReinaApp.oro, size: 28),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // COLOR con chips rápidos
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _campoTextoMovil(
                  label: 'COLOR DEL ANIMAL *',
                  controller: _colorCtrl,
                  hint: 'Ej. Colorado, Negro, Blanco...',
                  icono: Icons.palette,
                  validador: (v) => (v == null || v.trim().isEmpty) ? 'Indica el color' : null,
                ),
                const SizedBox(height: 8),
                // Chips de colores rápidos
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: kColoresComunes.map((c) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(c, style: const TextStyle(fontSize: 12)),
                          backgroundColor: _colorCtrl.text == c
                              ? FincaLaReinaApp.oro
                              : FincaLaReinaApp.negro4,
                          labelStyle: TextStyle(
                            color: _colorCtrl.text == c ? Colors.black : Colors.white70,
                            fontWeight: _colorCtrl.text == c ? FontWeight.bold : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: _colorCtrl.text == c ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5,
                          ),
                          onPressed: () => setState(() => _colorCtrl.text = c),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // PESO Y PRECIO
            Row(
              children: [
                Expanded(
                  child: _campoTextoMovil(
                    label: 'PESO (KG) *',
                    controller: _pesoCtrl,
                    hint: 'Ej. 350',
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
                    hint: 'Ej. 2500',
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

            // BANNER VALOR TOTAL ESTIMADO EN VIVO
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
                        'VALOR TOTAL ESTIMADO',
                        style: TextStyle(
                          color: FincaLaReinaApp.oro,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'Peso × Precio por Kilo',
                        style: TextStyle(color: FincaLaReinaApp.gris1, fontSize: 11),
                      ),
                    ],
                  ),
                  Text(
                    '₡${_formValorCalculado.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Observaciones
            _campoTextoMovil(
              label: 'OBSERVACIONES (OPCIONAL)',
              controller: _obsCtrl,
              hint: 'Detalles, vacunas, potrero, etc.',
              icono: Icons.notes,
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            // BOTÓN GRANDE REGISTRAR
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _guardando ? null : _guardarNuevo,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_rounded, color: Colors.black, size: 26),
                label: Text(
                  _guardando ? 'GUARDANDO EN LA NUBE...' : 'REGISTRAR ANIMAL',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FincaLaReinaApp.oro,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 2: INVENTARIO MÓVIL (TARJETAS EN VEZ DE TABLA DE PC)
  // ══════════════════════════════════════════════════════════
  Widget _vistaInventario() {
    return Column(
      children: [
        // Barra de búsqueda y contador
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          color: FincaLaReinaApp.negro,
          child: Column(
            children: [
              TextField(
                controller: _busquedaCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar por arete, nombre, raza...',
                  hintStyle: const TextStyle(color: FincaLaReinaApp.gris2, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: FincaLaReinaApp.oro),
                  suffixIcon: _filtroBusqueda.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                          onPressed: () => _busquedaCtrl.clear(),
                        )
                      : null,
                  filled: true,
                  fillColor: FincaLaReinaApp.negro4,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_ganadoFiltrado.length} de ${_ganado.length} animales',
                    style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Total: ₡${_totalValor.toStringAsFixed(0)}',
                    style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Lista de tarjetas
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
                            const Text(
                              'No se pudo conectar a la nube',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 12),
                            ),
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
                              const Icon(Icons.pets, color: FincaLaReinaApp.gris2, size: 54),
                              const SizedBox(height: 12),
                              Text(
                                _ganado.isEmpty
                                    ? 'No hay ganado registrado todavía.'
                                    : 'No se encontraron resultados para "$_filtroBusqueda"',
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
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                            itemCount: _ganadoFiltrado.length,
                            itemBuilder: (context, index) {
                              final g = _ganadoFiltrado[index];
                              return _tarjetaGanadoMovil(g);
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _tarjetaGanadoMovil(GanadoModel g) {
    final valorTotal = g.valorTotal ?? (g.pesoKg * g.precioKilo);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: FincaLaReinaApp.negro3,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FincaLaReinaApp.negro5),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera: Arete + Nombre + Botones
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Badge Arete Dorado
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: FincaLaReinaApp.negro,
                    border: Border.all(color: FincaLaReinaApp.oro, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.tag, color: FincaLaReinaApp.oro, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        g.numeroArete,
                        style: const TextStyle(
                          color: FincaLaReinaApp.oro,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Nombre
                Expanded(
                  child: Text(
                    g.nombre != null && g.nombre!.isNotEmpty ? g.nombre! : 'Sin nombre',
                    style: TextStyle(
                      color: g.nombre != null && g.nombre!.isNotEmpty ? Colors.white : FincaLaReinaApp.gris2,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Menú de opciones (Editar / Eliminar)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: FincaLaReinaApp.gris1),
                  color: FincaLaReinaApp.negro4,
                  onSelected: (val) {
                    if (val == 'editar') _abrirModalEdicion(g);
                    if (val == 'eliminar') _eliminarRegistro(g);
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'editar',
                      child: Row(
                        children: [
                          Icon(Icons.edit, color: FincaLaReinaApp.oro, size: 18),
                          SizedBox(width: 10),
                          Text('Editar animal', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'eliminar',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: FincaLaReinaApp.rojo, size: 18),
                          SizedBox(width: 10),
                          Text('Eliminar', style: TextStyle(color: FincaLaReinaApp.rojo)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Chips de Raza y Color
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FincaLaReinaApp.negro4,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: FincaLaReinaApp.negro5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.category, color: FincaLaReinaApp.oro2, size: 13),
                      const SizedBox(width: 5),
                      Text(
                        g.tipoRaza,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FincaLaReinaApp.negro4,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: FincaLaReinaApp.negro5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.palette, color: FincaLaReinaApp.oro2, size: 13),
                      const SizedBox(width: 5),
                      Text(
                        g.color,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Caja de Kilos y Precio
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: FincaLaReinaApp.negro2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: FincaLaReinaApp.negro5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PESO / PRECIO', style: TextStyle(color: FincaLaReinaApp.gris2, fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        '${g.pesoKg.toStringAsFixed(1)} kg  ×  ₡${g.precioKilo.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('VALOR TOTAL', style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        '₡${valorTotal.toStringAsFixed(0)}',
                        style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (g.observaciones != null && g.observaciones!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '📝 ${g.observaciones}',
                style: const TextStyle(color: FincaLaReinaApp.gris1, fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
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
          style: const TextStyle(
            color: FincaLaReinaApp.oro,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: esNumero
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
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
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: FincaLaReinaApp.negro5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: FincaLaReinaApp.rojo),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: FincaLaReinaApp.rojo, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // SCAFFOLD CON BOTONES ABAJO (ESTILO APP NATIVA)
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
              color: FincaLaReinaApp.oro.withOpacity(0.4),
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

      // Barra de navegación inferior nativa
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

            // Espacio central para el FAB (+)
            const SizedBox(width: 48),

            // Botón Derecha: 📋 Inventario
            InkWell(
              onTap: () => _irA(2),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _vistaActual == 2 ? Icons.inventory_2_rounded : Icons.inventory_2_outlined,
                      color: _vistaActual == 2 ? FincaLaReinaApp.oro : FincaLaReinaApp.gris1,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Inventario',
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
