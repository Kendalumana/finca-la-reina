import 'package:flutter/material.dart';
import 'api_service.dart';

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

class FormularioGanado extends StatefulWidget {
  final GanadoModel? animalAEditar;

  const FormularioGanado({super.key, this.animalAEditar});

  @override
  State<FormularioGanado> createState() => _FormularioGanadoState();
}

class _FormularioGanadoState extends State<FormularioGanado> {
  final _formKey = GlobalKey<FormState>();
  bool _cargando = false;

  late final TextEditingController _areteCtrl;
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _razaCtrl;
  late final TextEditingController _colorCtrl;
  late final TextEditingController _pesoCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _obsCtrl;

  bool get _esEdicion => widget.animalAEditar != null;

  @override
  void initState() {
    super.initState();
    final a = widget.animalAEditar;
    _areteCtrl = TextEditingController(text: a?.numeroArete ?? '');
    _nombreCtrl = TextEditingController(text: a?.nombre ?? '');
    _razaCtrl = TextEditingController(text: a?.tipoRaza ?? '');
    _colorCtrl = TextEditingController(text: a?.color ?? '');
    _pesoCtrl = TextEditingController(text: a != null ? a.pesoKg.toString() : '');
    _precioCtrl = TextEditingController(text: a != null ? a.precioKilo.toString() : '');
    _obsCtrl = TextEditingController(text: a?.observaciones ?? '');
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

  double get _valorTotal {
    final peso = double.tryParse(_pesoCtrl.text) ?? 0;
    final precio = double.tryParse(_precioCtrl.text) ?? 0;
    return peso * precio;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _cargando = true);
    try {
      final ganado = GanadoModel(
        id: widget.animalAEditar?.id,
        numeroArete: _areteCtrl.text.trim(),
        nombre: _nombreCtrl.text.trim(),
        tipoRaza: _razaCtrl.text.trim(),
        color: _colorCtrl.text.trim(),
        pesoKg: double.parse(_pesoCtrl.text),
        precioKilo: double.parse(_precioCtrl.text),
        observaciones: _obsCtrl.text.trim(),
      );

      if (_esEdicion) {
        await ApiService.actualizarGanado(widget.animalAEditar!.id!, ganado);
      } else {
        await ApiService.crearGanado(ganado);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_esEdicion
                ? '✅ Registro actualizado'
                : '✅ Animal registrado con éxito'),
            backgroundColor: const Color(0xFF2E7D32),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e'), backgroundColor: const Color(0xFFC0392B)),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const oro = Color(0xFFC9A84C);
    const fondo = Color(0xFF0D0D0D);
    const cardBg = Color(0xFF161616);

    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 2,
        title: Text(
          _esEdicion ? 'Editar Animal' : 'Nuevo Registro',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        iconTheme: const IconThemeData(color: oro),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          onChanged: () => setState(() {}),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _campo('Número de Arete *', _areteCtrl,
                  hint: 'Ej: A-12345', requerido: true),
              _campo('Nombre del Animal', _nombreCtrl,
                  hint: 'Opcional, ej: Toro Bravo'),

              // Selector autocompletable de razas de Costa Rica
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TIPO / RAZA (COSTA RICA) *',
                      style: TextStyle(
                        color: Color(0xFFAAAAAA),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Autocomplete<String>(
                      initialValue: TextEditingValue(text: _razaCtrl.text),
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return kRazasCostaRica;
                        }
                        return kRazasCostaRica.where((String option) {
                          return option.toLowerCase().contains(
                                textEditingValue.text.toLowerCase(),
                              );
                        });
                      },
                      onSelected: (String selection) {
                        _razaCtrl.text = selection;
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onFieldSubmitted) {
                        controller.addListener(() {
                          _razaCtrl.text = controller.text;
                        });
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Toca o escribe para buscar raza...',
                            hintStyle: TextStyle(color: Colors.grey.shade600),
                            suffixIcon: const Icon(Icons.arrow_drop_down, color: oro),
                            filled: true,
                            fillColor: const Color(0xFF222222),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: oro),
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Raza requerida'
                              : null,
                        );
                      },
                      optionsViewBuilder: (context, onSelected, options) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 8,
                            color: const Color(0xFF222222),
                            borderRadius: BorderRadius.circular(10),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 250, maxWidth: 320),
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: options.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final String option = options.elementAt(index);
                                  return ListTile(
                                    title: Text(option, style: const TextStyle(color: Colors.white, fontSize: 14)),
                                    onTap: () => onSelected(option),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              _campo('Color *', _colorCtrl,
                  hint: 'Ej: Rojo, Negro, Bayo', requerido: true),
              _campo('Peso (Kg) *', _pesoCtrl,
                  hint: 'Ej: 350.5',
                  teclado: const TextInputType.numberWithOptions(decimal: true),
                  requerido: true),
              _campo('Precio por Kilo *', _precioCtrl,
                  hint: 'Ej: 1100',
                  teclado: const TextInputType.numberWithOptions(decimal: true),
                  requerido: true),
              _campo('Observaciones', _obsCtrl,
                  hint: 'Opcional (tratamientos, procedencia...)', maxLineas: 3),
              const SizedBox(height: 12),

              // Calculadora automática
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: oro),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('💰 VALOR TOTAL:',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                    Text(
                      '₡ ${_valorTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: oro,
                          fontSize: 22,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _cargando ? null : _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: oro,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _cargando
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5),
                      )
                    : Text(
                        _esEdicion ? 'GUARDAR CAMBIOS' : 'REGISTRAR ANIMAL',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: Colors.black),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(
    String label,
    TextEditingController ctrl, {
    String hint = '',
    bool requerido = false,
    TextInputType teclado = TextInputType.text,
    int maxLineas = 1,
  }) {
    const oro = Color(0xFFC9A84C);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFFAAAAAA),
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
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade600),
              filled: true,
              fillColor: const Color(0xFF222222),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: oro),
              ),
            ),
            validator: requerido
                ? (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
                : null,
          ),
        ],
      ),
    );
  }
}
