import 'package:flutter/material.dart';
import 'api_service.dart';

void main() {
  runApp(const FincaLaReinaApp());
}

class FincaLaReinaApp extends StatelessWidget {
  const FincaLaReinaApp({super.key});

  static const Color oro = Color(0xFFC9A84C);
  static const Color oro2 = Color(0xFFA67C2E);
  static const Color oroTenue = Color(0xFF3A2E10);
  static const Color negro = Color(0xFF000000);
  static const Color negro2 = Color(0xFF0D0D0D);
  static const Color negro3 = Color(0xFF161616);
  static const Color negro4 = Color(0xFF222222);
  static const Color negro5 = Color(0xFF2E2E2E);
  static const Color gris1 = Color(0xFFAAAAAA);
  static const Color gris2 = Color(0xFF666666);
  static const Color rojo = Color(0xFFC0392B);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finca La Reina – Registro de Ganado',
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

const List<String> kRazasCostaRica = [
  'Brahman',
  'Brahman Comercial',
  'Angus Negro',
  'Angus Rojo',
  'Nelore',
  'Charolais',
  'Charbray',
  'Brangus',
  'Gyr (Cebú)',
  'Guzerá',
  'Indubrasil',
  'Santa Gertrudis',
  'Beefmaster',
  'Limousin',
  'Simmental',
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
  'Ternera',
  'Ternero',
  'Repasto',
  'Novillo',
  'Torete',
  'Vaca',
  'Toro',
  'Mestizo',
  'Cruce Brahman-Holstein',
  'Cruce Brahman-Angus',
  'Cruce Brahman-Jersey',
];

class DashboardPrincipal extends StatefulWidget {
  const DashboardPrincipal({super.key});

  @override
  State<DashboardPrincipal> createState() => _DashboardPrincipalState();
}

class _DashboardPrincipalState extends State<DashboardPrincipal> {
  int _vistaActual = 0; // 0 = Inicio, 1 = Registrar, 2 = Animales (Tabla)
  List<GanadoModel> _ganado = [];
  bool _cargando = true;
  String? _error;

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
  }

  @override
  void dispose() {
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
    if (index == 0 || index == 2) _cargarDatos();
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

  Future<void> _guardarNuevo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final nuevo = GanadoModel(
        numeroArete: _areteCtrl.text.trim(),
        nombre: _nombreCtrl.text.trim(),
        tipoRaza: _razaCtrl.text.trim(),
        color: _colorCtrl.text.trim(),
        pesoKg: double.parse(_pesoCtrl.text),
        precioKilo: double.parse(_precioCtrl.text),
        observaciones: _obsCtrl.text.trim(),
      );
      await ApiService.crearGanado(nuevo);
      if (mounted) {
        _mostrarToast('✅ Registro guardado exitosamente');
        _limpiarFormulario();
        _irA(2); // Ir a la tabla directamente
      }
    } catch (e) {
      if (mounted) _mostrarToast('❌ Error al guardar: $e', esError: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _limpiarFormulario() {
    _areteCtrl.clear();
    _nombreCtrl.clear();
    _razaCtrl.clear();
    _colorCtrl.clear();
    _pesoCtrl.clear();
    _precioCtrl.clear();
    _obsCtrl.clear();
  }

  void _mostrarToast(String msg, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: esError ? FincaLaReinaApp.rojo : const Color(0xFF2E7D32),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _abrirModalEdicion(GanadoModel g) {
    final areteE = TextEditingController(text: g.numeroArete);
    final nombreE = TextEditingController(text: g.nombre ?? '');
    final razaE = TextEditingController(text: g.tipoRaza);
    final colorE = TextEditingController(text: g.color);
    final pesoE = TextEditingController(text: g.pesoKg.toString());
    final precioE = TextEditingController(text: g.precioKilo.toString());
    final obsE = TextEditingController(text: g.observaciones ?? '');

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final p = double.tryParse(pesoE.text) ?? 0.0;
            final k = double.tryParse(precioE.text) ?? 0.0;
            final valorE = p * k;

            return Dialog(
              backgroundColor: FincaLaReinaApp.negro3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: FincaLaReinaApp.negro5),
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 650),
                padding: const EdgeInsets.all(28),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '✏️ Editar Registro',
                            style: TextStyle(
                              color: FincaLaReinaApp.oro,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close, color: FincaLaReinaApp.gris1),
                          ),
                        ],
                      ),
                      const Divider(color: FincaLaReinaApp.negro5, height: 24),
                      Row(
                        children: [
                          Expanded(child: _campoTexto('Número de Arete *', areteE)),
                          const SizedBox(width: 14),
                          Expanded(child: _campoTexto('Nombre del Animal', nombreE)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _campoTexto('Tipo / Raza *', razaE)),
                          const SizedBox(width: 14),
                          Expanded(child: _campoTexto('Color *', colorE)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _campoTexto(
                              'Peso (Kg) *',
                              pesoE,
                              teclado: TextInputType.number,
                              onChanged: (_) => setModalState(() {}),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _campoTexto(
                              'Precio por Kilo *',
                              precioE,
                              teclado: TextInputType.number,
                              onChanged: (_) => setModalState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _campoTexto('Observaciones', obsE, maxLineas: 2),
                      const SizedBox(height: 18),

                      // Valor recalculado
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          color: FincaLaReinaApp.negro,
                          border: Border.all(color: FincaLaReinaApp.oro2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('💰 VALOR TOTAL:',
                                style: TextStyle(color: FincaLaReinaApp.gris1, fontWeight: FontWeight.bold)),
                            Text(
                              '₡ ${valorE.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: FincaLaReinaApp.oro,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      Row(
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: FincaLaReinaApp.negro5),
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                            ),
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancelar', style: TextStyle(color: FincaLaReinaApp.gris1)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: FincaLaReinaApp.oro,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () async {
                                final actualizado = GanadoModel(
                                  id: g.id,
                                  numeroArete: areteE.text.trim(),
                                  nombre: nombreE.text.trim(),
                                  tipoRaza: razaE.text.trim(),
                                  color: colorE.text.trim(),
                                  pesoKg: double.parse(pesoE.text),
                                  precioKilo: double.parse(precioE.text),
                                  observaciones: obsE.text.trim(),
                                );
                                try {
                                  await ApiService.actualizarGanado(g.id!, actualizado);
                                  Navigator.pop(ctx);
                                  _mostrarToast('✅ Registro actualizado');
                                  _cargarDatos();
                                } catch (e) {
                                  _mostrarToast('❌ Error: $e', esError: true);
                                }
                              },
                              child: const Text(
                                'GUARDAR CAMBIOS',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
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
        title: const Text('Eliminar Animal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('¿Deseas eliminar el animal con arete ${g.numeroArete}?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: FincaLaReinaApp.rojo)),
          ),
        ],
      ),
    );
    if (conf == true && g.id != null) {
      try {
        await ApiService.eliminarGanado(g.id!);
        _mostrarToast('🗑️ Registro eliminado');
        _cargarDatos();
      } catch (e) {
        _mostrarToast('Error al eliminar: $e', esError: true);
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // HEADER ELEGANTE IDÉNTICO AL HTML
  // ══════════════════════════════════════════════════════════
  Widget _construirHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: const BoxDecoration(
        color: FincaLaReinaApp.negro,
        border: Border(bottom: BorderSide(color: FincaLaReinaApp.oro, width: 2)),
        boxShadow: [
          BoxShadow(color: Colors.black87, blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: FincaLaReinaApp.oro, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/logo.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: FincaLaReinaApp.oro),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 38, color: FincaLaReinaApp.oro2),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'FINCA LA REINA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'SISTEMA DE REGISTRO DE GANADO',
                style: TextStyle(
                  color: FincaLaReinaApp.oro,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Tabs de navegación
          Wrap(
            spacing: 8,
            children: [
              _botonTab(0, '🏠 Inicio'),
              _botonTab(1, '➕ Registrar'),
              _botonTab(2, '📋 Animales'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _botonTab(int index, String label) {
    final activo = _vistaActual == index;
    return InkWell(
      onTap: () => _irA(index),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: activo ? FincaLaReinaApp.oro : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: activo ? FincaLaReinaApp.oro : FincaLaReinaApp.negro5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: activo ? Colors.black : FincaLaReinaApp.gris1,
            fontWeight: activo ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 1: INICIO (HOME PANTALLA COMPLETA)
  // ══════════════════════════════════════════════════════════
  Widget _vistaInicio() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo grande centrado con halo dorado
            Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: FincaLaReinaApp.oro, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: FincaLaReinaApp.oro.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/logo.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 80, color: FincaLaReinaApp.oro),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'FINCA LA REINA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'SISTEMA DE REGISTRO DE GANADO',
              style: TextStyle(
                color: FincaLaReinaApp.oro,
                fontSize: 12,
                letterSpacing: 3,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '✝   ♥   🔰',
              style: TextStyle(color: FincaLaReinaApp.oro2, fontSize: 16, letterSpacing: 8),
            ),
            const SizedBox(height: 32),

            // Tarjetas de estadísticas
            Wrap(
              spacing: 16,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                _cajaEstadistica(
                  _cargando ? '—' : _ganado.length.toString(),
                  'ANIMALES',
                ),
                _cajaEstadistica(
                  _cargando ? '—' : '₡${_totalValor.toStringAsFixed(0)}',
                  'VALOR TOTAL',
                ),
                _cajaEstadistica(
                  _cargando ? '—' : '${_totalKilos.toStringAsFixed(0)} Kg',
                  'KG TOTALES',
                ),
              ],
            ),
            const SizedBox(height: 36),

            // Botones de acción principales
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _irA(1),
                  icon: const Icon(Icons.add, color: Colors.black),
                  label: const Text(
                    'REGISTRAR ANIMAL',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FincaLaReinaApp.oro,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _irA(2),
                  icon: const Icon(Icons.table_chart, color: FincaLaReinaApp.oro),
                  label: const Text(
                    'VER REGISTROS',
                    style: TextStyle(color: FincaLaReinaApp.oro, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: FincaLaReinaApp.oro, width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cajaEstadistica(String valor, String etiqueta) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: FincaLaReinaApp.negro3,
        border: Border.all(color: FincaLaReinaApp.negro5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: const TextStyle(
              color: FincaLaReinaApp.oro,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            etiqueta,
            style: const TextStyle(
              color: FincaLaReinaApp.gris2,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // VISTA 2: FORMULARIO DE REGISTRO
  // ══════════════════════════════════════════════════════════
  Widget _vistaFormulario() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 820),
        padding: const EdgeInsets.all(28),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: () => _irA(0),
                icon: const Icon(Icons.arrow_back, color: FincaLaReinaApp.oro, size: 18),
                label: const Text('← Volver al Menú', style: TextStyle(color: FincaLaReinaApp.gris1)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: FincaLaReinaApp.negro5),
                  backgroundColor: FincaLaReinaApp.negro4,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: FincaLaReinaApp.negro3,
                  border: Border.all(color: FincaLaReinaApp.negro5),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Colors.black54, blurRadius: 20, offset: Offset(0, 8)),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  onChanged: () => setState(() {}),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: FincaLaReinaApp.oroTenue,
                              border: Border.all(color: FincaLaReinaApp.oro2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add, color: FincaLaReinaApp.oro, size: 20),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Registrar Animal',
                            style: TextStyle(
                              color: FincaLaReinaApp.oro,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          '★   ✦   ★',
                          style: TextStyle(color: FincaLaReinaApp.oro2, fontSize: 13, letterSpacing: 8),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: _campoTexto(
                              'Número de Arete *',
                              _areteCtrl,
                              hint: 'Ej: A-12345',
                              requerido: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _campoTexto(
                              'Nombre del Animal',
                              _nombreCtrl,
                              hint: 'Opcional, ej: Toro Bravo',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Raza con catálogo Costa Rica
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TIPO / RAZA (COSTA RICA) *',
                            style: TextStyle(
                              color: FincaLaReinaApp.gris1,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Autocomplete<String>(
                            optionsBuilder: (TextEditingValue tv) {
                              if (tv.text.isEmpty) return kRazasCostaRica;
                              return kRazasCostaRica.where((r) =>
                                  r.toLowerCase().contains(tv.text.toLowerCase()));
                            },
                            onSelected: (sel) => _razaCtrl.text = sel,
                            fieldViewBuilder: (ctx, ctrl, focus, _) {
                              ctrl.addListener(() => _razaCtrl.text = ctrl.text);
                              return TextFormField(
                                controller: ctrl,
                                focusNode: focus,
                                style: const TextStyle(color: Colors.white),
                                decoration: _decoracionInput('Escribí o seleccioná la raza…')
                                    .copyWith(suffixIcon: const Icon(Icons.arrow_drop_down, color: FincaLaReinaApp.oro)),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _campoTexto(
                              'Color *',
                              _colorCtrl,
                              hint: 'Ej: Rojo, Negro, Bayo',
                              requerido: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _campoTexto(
                              'Peso (Kg) *',
                              _pesoCtrl,
                              hint: 'Ej: 350.5',
                              teclado: TextInputType.number,
                              requerido: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _campoTexto(
                        'Precio por Kilo *',
                        _precioCtrl,
                        hint: 'Ej: 1100',
                        teclado: TextInputType.number,
                        requerido: true,
                      ),
                      const SizedBox(height: 16),

                      _campoTexto(
                        'Observaciones',
                        _obsCtrl,
                        hint: 'Notas adicionales (opcional)...',
                        maxLineas: 2,
                      ),
                      const SizedBox(height: 20),

                      // Calculadora valor total
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: FincaLaReinaApp.negro,
                          border: Border.all(color: FincaLaReinaApp.oro2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '💰 VALOR TOTAL CALCULADO',
                              style: TextStyle(
                                color: FincaLaReinaApp.gris1,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              '₡ ${_formValorCalculado.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: FincaLaReinaApp.oro,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: _guardando ? null : _guardarNuevo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FincaLaReinaApp.oro,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _guardando
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5),
                              )
                            : const Text(
                                'GUARDAR REGISTRO',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => _irA(0),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: FincaLaReinaApp.negro5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Cancelar — Volver al Menú', style: TextStyle(color: FincaLaReinaApp.gris2)),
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

  // ══════════════════════════════════════════════════════════
  // VISTA 3: TABLA DE ANIMALES A PANTALLA COMPLETA
  // ══════════════════════════════════════════════════════════
  Widget _vistaTabla() {
    return Column(
      children: [
        // Hero bar de la tabla
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          color: FincaLaReinaApp.negro,
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => _irA(0),
                icon: const Icon(Icons.arrow_back, color: FincaLaReinaApp.oro, size: 16),
                label: const Text('← Menú', style: TextStyle(color: FincaLaReinaApp.gris1, fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: FincaLaReinaApp.negro5),
                  backgroundColor: FincaLaReinaApp.negro4,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                '📋 Animales Registrados',
                style: TextStyle(
                  color: FincaLaReinaApp.oro,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                decoration: BoxDecoration(
                  color: FincaLaReinaApp.oroTenue,
                  border: Border.all(color: FincaLaReinaApp.oro2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_ganado.length} animal${_ganado.length != 1 ? 'es' : ''}',
                  style: const TextStyle(color: FincaLaReinaApp.oro, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _cargarDatos,
                icon: const Icon(Icons.refresh, color: FincaLaReinaApp.gris1, size: 16),
                label: const Text('Actualizar', style: TextStyle(color: FincaLaReinaApp.gris1, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FincaLaReinaApp.negro4,
                  side: const BorderSide(color: FincaLaReinaApp.negro5),
                ),
              ),
            ],
          ),
        ),

        // Cuerpo de la tabla
        Expanded(
          child: _cargando
              ? const Center(child: CircularProgressIndicator(color: FincaLaReinaApp.oro))
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.wifi_off, color: FincaLaReinaApp.rojo, size: 60),
                          const SizedBox(height: 14),
                          Text('No se pudo conectar a la API: $_error',
                              style: const TextStyle(color: Colors.white70)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _cargarDatos,
                            style: ElevatedButton.styleFrom(backgroundColor: FincaLaReinaApp.oro),
                            child: const Text('Reintentar', style: TextStyle(color: Colors.black)),
                          ),
                        ],
                      ),
                    )
                  : _ganado.isEmpty
                      ? const Center(
                          child: Text(
                            '🐄 No hay animales registrados aún.\nToca en "➕ Registrar" para agregar el primero.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: FincaLaReinaApp.gris2, fontSize: 15, height: 1.5),
                          ),
                        )
                      : Container(
                          margin: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            border: Border.all(color: FincaLaReinaApp.negro5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  headingRowColor: MaterialStateProperty.all(FincaLaReinaApp.negro),
                                  dataRowColor: MaterialStateProperty.resolveWith(
                                    (states) => states.contains(MaterialState.hovered)
                                        ? FincaLaReinaApp.negro4
                                        : FincaLaReinaApp.negro3,
                                  ),
                                  dividerThickness: 1,
                                  horizontalMargin: 20,
                                  columnSpacing: 24,
                                  columns: const [
                                    DataColumn(label: Text('ARETE', style: _colHeaderStyle)),
                                    DataColumn(label: Text('NOMBRE', style: _colHeaderStyle)),
                                    DataColumn(label: Text('RAZA / TIPO', style: _colHeaderStyle)),
                                    DataColumn(label: Text('COLOR', style: _colHeaderStyle)),
                                    DataColumn(label: Text('PESO (KG)', style: _colHeaderStyle)),
                                    DataColumn(label: Text('₡/KG', style: _colHeaderStyle)),
                                    DataColumn(label: Text('VALOR TOTAL', style: _colHeaderStyle)),
                                    DataColumn(label: Text('FECHA', style: _colHeaderStyle)),
                                    DataColumn(label: Text('ACCIONES', style: _colHeaderStyle)),
                                  ],
                                  rows: _ganado.map((g) {
                                    final val = g.valorTotal ?? (g.pesoKg * g.precioKilo);
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: FincaLaReinaApp.negro,
                                              border: Border.all(color: FincaLaReinaApp.oro),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: Text(
                                              g.numeroArete,
                                              style: const TextStyle(
                                                color: FincaLaReinaApp.oro,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(Text(g.nombre ?? '—', style: const TextStyle(color: Colors.white))),
                                        DataCell(Text(g.tipoRaza, style: const TextStyle(color: FincaLaReinaApp.gris1))),
                                        DataCell(Text(g.color, style: const TextStyle(color: FincaLaReinaApp.gris1))),
                                        DataCell(Text('${g.pesoKg} Kg', style: const TextStyle(color: FincaLaReinaApp.gris1))),
                                        DataCell(Text('₡${g.precioKilo.toStringAsFixed(2)}', style: const TextStyle(color: FincaLaReinaApp.gris1))),
                                        DataCell(
                                          Text(
                                            '₡${val.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              color: FincaLaReinaApp.oro,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            g.fechaRegistro != null && g.fechaRegistro!.length >= 10
                                                ? g.fechaRegistro!.substring(0, 10)
                                                : '—',
                                            style: const TextStyle(color: FincaLaReinaApp.gris2, fontSize: 12),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              OutlinedButton.icon(
                                                onPressed: () => _abrirModalEdicion(g),
                                                icon: const Icon(Icons.edit, size: 14, color: FincaLaReinaApp.oro),
                                                label: const Text('Editar', style: TextStyle(color: FincaLaReinaApp.oro, fontSize: 11)),
                                                style: OutlinedButton.styleFrom(
                                                  side: const BorderSide(color: FincaLaReinaApp.oro2),
                                                  backgroundColor: FincaLaReinaApp.oroTenue,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              OutlinedButton.icon(
                                                onPressed: () => _eliminarRegistro(g),
                                                icon: const Icon(Icons.delete_outline, size: 14, color: FincaLaReinaApp.rojo),
                                                label: const Text('Eliminar', style: TextStyle(color: FincaLaReinaApp.rojo, fontSize: 11)),
                                                style: OutlinedButton.styleFrom(
                                                  side: const BorderSide(color: Color(0xFF5A1A1A)),
                                                  backgroundColor: Colors.transparent,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
        ),
      ],
    );
  }

  static const TextStyle _colHeaderStyle = TextStyle(
    color: FincaLaReinaApp.oro,
    fontSize: 11,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.2,
  );

  Widget _campoTexto(
    String label,
    TextEditingController ctrl, {
    String hint = '',
    bool requerido = false,
    TextInputType teclado = TextInputType.text,
    int maxLineas = 1,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: FincaLaReinaApp.gris1,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: teclado,
          maxLines: maxLineas,
          onChanged: onChanged,
          style: const TextStyle(color: Colors.white),
          decoration: _decoracionInput(hint),
          validator: requerido
              ? (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
              : null,
        ),
      ],
    );
  }

  InputDecoration _decoracionInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: FincaLaReinaApp.gris2),
      filled: true,
      fillColor: FincaLaReinaApp.negro4,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: FincaLaReinaApp.negro5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: FincaLaReinaApp.negro5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: FincaLaReinaApp.oro),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _construirHeader(),
            Expanded(
              child: IndexedStack(
                index: _vistaActual,
                children: [
                  _vistaInicio(),
                  _vistaFormulario(),
                  _vistaTabla(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
