import 'package:flutter/material.dart';
import 'api_service.dart';
import 'formulario_ganado.dart';

class ListaGanado extends StatefulWidget {
  const ListaGanado({super.key});

  @override
  State<ListaGanado> createState() => _ListaGanadoState();
}

class _ListaGanadoState extends State<ListaGanado> {
  List<GanadoModel> _lista = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final data = await ApiService.listarGanado();
      setState(() => _lista = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _configurarIp() {
    final ipCtrl = TextEditingController(text: baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161616),
        title: const Text('Configurar Servidor',
            style: TextStyle(color: Color(0xFFC9A84C), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dirección IP de la API FastAPI:',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: ipCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF222222),
                hintText: 'https://finca-la-reina.onrender.com',
                hintStyle: TextStyle(color: Colors.grey.shade600),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A84C)),
            onPressed: () {
              baseUrl = ipCtrl.text.trim();
              Navigator.pop(ctx);
              _cargar();
            },
            child: const Text('Guardar y Reconectar',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminar(GanadoModel g) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF161616),
        title: const Text('Eliminar Animal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('¿Deseas eliminar el animal con arete ${g.numeroArete}?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar', style: TextStyle(color: Color(0xFFC0392B)))),
        ],
      ),
    );
    if (confirm == true && g.id != null) {
      try {
        await ApiService.eliminarGanado(g.id!);
        _cargar();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const oro = Color(0xFFC9A84C);
    const fondo = Color(0xFF0D0D0D);

    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 2,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: oro, width: 1.5),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/logo.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: oro, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FINCA LA REINA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  '${_lista.length} animales registrados',
                  style: const TextStyle(color: oro, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_ethernet, color: oro),
            tooltip: 'Configurar IP',
            onPressed: _configurarIp,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Actualizar lista',
            onPressed: _cargar,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: oro))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, color: Color(0xFFC0392B), size: 64),
                        const SizedBox(height: 16),
                        const Text('No se pudo conectar a la API',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          'Servidor: $baseUrl\nVerifica que tu PC y el celular estén en el mismo Wi-Fi.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _configurarIp,
                          icon: const Icon(Icons.settings, color: Colors.black),
                          label: const Text('Cambiar IP Servidor',
                              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: oro),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _cargar,
                          child: const Text('Reintentar conexión', style: TextStyle(color: oro)),
                        ),
                      ],
                    ),
                  ),
                )
              : _lista.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pets, color: Colors.grey.shade700, size: 80),
                          const SizedBox(height: 16),
                          Text('No hay animales registrados',
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 18)),
                          const SizedBox(height: 8),
                          Text('Toca el botón + para registrar uno',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: _lista.length,
                      itemBuilder: (_, i) => _tarjeta(_lista[i]),
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormularioGanado()),
          );
          if (res == true) _cargar();
        },
        backgroundColor: oro,
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text('Registrar Animal',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }

  Widget _tarjeta(GanadoModel g) {
    const oro = Color(0xFFC9A84C);
    return Card(
      color: const Color(0xFF161616),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withOpacity(0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: oro),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text('# ${g.numeroArete}',
                          style: const TextStyle(color: oro, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                    if (g.nombre != null && g.nombre!.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Text(g.nombre!,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    ]
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: oro, size: 20),
                      tooltip: 'Editar animal',
                      onPressed: () async {
                        final res = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FormularioGanado(animalAEditar: g),
                          ),
                        );
                        if (res == true) _cargar();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Color(0xFFC0392B), size: 20),
                      tooltip: 'Eliminar animal',
                      onPressed: () => _eliminar(g),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _chip(Icons.category, g.tipoRaza),
                _chip(Icons.palette, g.color),
                _chip(Icons.monitor_weight, '${g.pesoKg} Kg'),
                _chip(Icons.monetization_on, '₡${g.precioKilo}/Kg'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('VALOR TOTAL:',
                      style: TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 1)),
                  Text(
                    '₡ ${g.valorTotal?.toStringAsFixed(2) ?? "---"}',
                    style: const TextStyle(
                      color: oro,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            if (g.observaciones != null && g.observaciones!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Nota: ${g.observaciones}',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF222222),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFFC9A84C)),
          const SizedBox(width: 4),
          Text(texto, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
