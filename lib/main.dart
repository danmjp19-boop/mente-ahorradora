import 'package:flutter/material.dart';
import 'pages/ahorro_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter_file_saver/flutter_file_saver.dart';
import 'dart:typed_data';

Future<void> _respaldarMesAnterior() async {
  final
import 'package:flutter_file_saver/flutter_file_saver.dart';
import 'dart:typed_data';

Future<void> _respaldarMesAnterior() async {
  final prefs = await SharedPreferences.getInstance();

  final ahora = DateTime.now();
  final mesActual = DateFormat('yyyy-MM').format(ahora);
  final ultimoMes = prefs.getString('ultimo_mes_activo');

  if (ultimoMes == null) {
    await prefs.setString('ultimo_mes_activo', mesActual);
    return;
  }

  if (ultimoMes == mesActual) return;

  final claveRespaldo = 'respaldo_$ultimoMes';

  // Nunca sobrescribir un respaldo existente.
  if (!prefs.containsKey(claveRespaldo)) {
    final datos = {
      'ingresos': prefs.getStringList('lista_ingresos') ?? [],
      'gastos': prefs.getStringList('lista_gastos') ?? [],
      'metas': prefs.getStringList('mis_metas') ?? [],
      'metas_ahorro': prefs.getStringList('mis_metas_ahorro') ?? [],
      'habitos': prefs.getStringList('lista_habitos') ?? [],
    };

    await prefs.setString(
      claveRespaldo,
      jsonEncode(datos),
    );
  }

  await prefs.setString('ultimo_mes_activo', mesActual);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _respaldarMesAnterior();

  runApp(const HabitosDeRiquezaApp());
}

class HabitosDeRiquezaApp extends StatelessWidget {
  const HabitosDeRiquezaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hábitos de Riqueza',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C9A7),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const InicioPage(),
    );
  }
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int cantidadMetas = 0;

  @override
  void initState() {
    super.initState();
    _cargarCantidadMetas();
  }

  Future<void> _cargarCantidadMetas() async {
    final prefs = await SharedPreferences.getInstance();
    final datos = prefs.getStringList('mis_metas') ?? [];

    if (!mounted) return;

    setState(() {
      cantidadMetas = datos.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hábitos de Riqueza 💰',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
               child: Image.asset(
                 '19BB50CE-CA47-42F2-98DB-22B36859D20B.PNG',
                 height: 105,
                 width: 105,
                 fit: BoxFit.contain,
               ),
              ),

              const SizedBox(height: 20),
              const Text(
                'Construye tu riqueza,\nun hábito a la vez.',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 14),

              Text(
                'No se trata de ganar más solamente. '
                'Se trata de aprender a administrar mejor lo que ya tienes.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade400,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              _tarjetaPrincipal(),

const SizedBox(height: 20),

Card(
  child: ListTile(
    leading: const Icon(
      Icons.calendar_month,
      color: Color(0xFFD6A637),
    ),
    title: const Text('Historial mensual'),
    subtitle: const Text('Consulta tus respaldos anteriores'),
    trailing: const Icon(Icons.arrow_forward_ios, size: 18),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const HistorialMensualPage(),
        ),
      );
    },
  ),
),

const SizedBox(height: 25),

              const Text(
                'Tus hábitos de hoy',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              
Row(
  children: [
    Expanded(
      child: _tarjetaEstadistica(
        icono: Icons.savings_outlined,
        titulo: 'Ahorro',
        valor: '\$0',
      ),
    ),
    const SizedBox(width: 12),

    Expanded(
      child: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MetasPage(),
            ),
          );
          await _cargarCantidadMetas();
        },
        child: _tarjetaEstadistica(
          icono: Icons.track_changes,
          titulo: 'Metas',
          valor: cantidadMetas.toString(),
        ),
      ),
    ),
    const SizedBox(width: 12),

    Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DineroPage(),
            ),
          );
        },
        child: _tarjetaEstadistica(
          icono: Icons.account_balance_wallet,
          titulo: 'Mi dinero',
          valor: 'Ver',
        ),
      ),
    ),
  ],
),

              const SizedBox(height: 25),

              const Text(
                'Principios de riqueza',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              _principio(
                Icons.psychology_outlined,
                'Mentalidad',
                'Piensa a largo plazo y toma decisiones conscientes con tu dinero.',
              ),

              _principio(
                Icons.savings_outlined,
                'Ahorro',
                'Haz del ahorro un hábito antes de convertirlo en una obligación.',
              ),

              _principio(
                Icons.trending_up,
                'Crecimiento',
                'Pequeñas mejoras constantes pueden convertirse en grandes resultados.',
              ),

              const SizedBox(height: 30),

              SizedBox(
  width: double.infinity,
  child: FilledButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CaminoPage(),
        ),
      );
    },
    icon: const Icon(Icons.arrow_forward),
    label: const Padding(
      padding: EdgeInsets.symmetric(vertical: 14),
      child: Text(
        'Comenzar mi camino',
        style: TextStyle(fontSize: 16),
      ),
    ),
  ),
),
              const SizedBox(height: 25),

const Text(
  'Desarrollado por DH © 2026',
  textAlign: TextAlign.center,
  style: TextStyle(
    fontSize: 12,
    color: Colors.grey,
  ),
),

const SizedBox(height: 5),

const Text(
  'Versión 1.0.0',
  textAlign: TextAlign.center,
  style: TextStyle(
    fontSize: 11,
    color: Colors.grey,
  ),
),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaPrincipal() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF00C9A7),
            Color(0xFF087F8C),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 35,
            color: Colors.white,
          ),
          SizedBox(height: 18),
          Text(
            'Tu riqueza comienza con una decisión.',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Organiza tu dinero, crea hábitos y trabaja por tus metas.',
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaEstadistica({
    required IconData icono,
    required String titulo,
    required String valor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF151C31),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: const Color(0xFF00C9A7),
            size: 28,
          ),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: TextStyle(
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _principio(
    IconData icono,
    String titulo,
    String descripcion,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF151C31),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: const Color(0xFF00C9A7),
            size: 30,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  descripcion,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class CaminoPage extends StatelessWidget {
  const CaminoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi camino',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Comienza tu camino 💰',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Vamos a construir tus hábitos financieros paso a paso.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              _opcion(
                context,
                Icons.account_balance_wallet_outlined,
                'Organizar mi dinero',
                'Conoce cuánto tienes y cómo estás utilizando tu dinero.',
              ),

              _opcion(
                context,
                Icons.savings_outlined,
                'Crear mi primer hábito',
                'Empieza con un hábito sencillo de ahorro.',
              ),

              _opcion(
                context,
                Icons.flag_outlined,
                'Crear una meta',
                'Define algo que quieras conseguir y cuánto necesitas.',
              ),
            ],
          ),
        ),
      ),
    );
  }    
}

class MetasPage extends StatefulWidget {
  const MetasPage({super.key});

  @override
  State<MetasPage> createState() => _MetasPageState();
}

class _MetasPageState extends State<MetasPage> {
  List<Map<String, dynamic>> metas = [];

  @override
  void initState() {
    super.initState();
    _cargarMetas();
  }

  Future<void> _cargarMetas() async {
    final prefs = await SharedPreferences.getInstance();
    final datos = prefs.getStringList('mis_metas') ?? [];

    if (!mounted) return;

    setState(() {
      metas = datos.map((item) {
        return Map<String, dynamic>.from(jsonDecode(item));
      }).toList();
    });
  }

  Future<void> _guardarMetas() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'mis_metas',
      metas.map((meta) => jsonEncode(meta)).toList(),
    );
  }

  Future<void> _crearMeta() async {
    final nombre = TextEditingController();
    final valor = TextEditingController();
    DateTime? fecha;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, actualizar) {
            return AlertDialog(
              title: const Text('Nueva meta de ahorro'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombre,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la meta',
                        hintText: 'Ej: Comprar una moto',
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: valor,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FormatoMiles()],
                      decoration: const InputDecoration(
                        labelText: 'Valor que necesitas',
                        prefixText: '\$ ',
                      ),
                    ),
                    const SizedBox(height: 15),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month),
                      title: const Text('Fecha límite'),
                      subtitle: Text(
                        fecha == null
                            ? 'Seleccionar fecha'
                            : DateFormat('dd/MM/yyyy').format(fecha!),
                      ),
                      onTap: () async {
                        final seleccion = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );

                        if (seleccion != null) {
                          actualizar(() => fecha = seleccion);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final cantidad = double.tryParse(
                      valor.text.replaceAll('.', '').replaceAll(',', '.'),
                    );

                    if (nombre.text.trim().isEmpty ||
                        cantidad == null ||
                        cantidad <= 0 ||
                        fecha == null) {
                      return;
                    }

                    setState(() {
                      metas.add({
                        'nombre': nombre.text.trim(),
                        'objetivo': cantidad,
                        'ahorrado': 0.0,
                        'fecha': fecha!.toIso8601String(),
                      });
                    });

                    await _guardarMetas();

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Crear meta'),
                ),
              ],
            );
          },
        );
      },
    );

    nombre.dispose();
    valor.dispose();
  }

  Future<void> _registrarAbono(int indice) async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Registrar ahorro'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FormatoMiles()],
          decoration: const InputDecoration(
            labelText: 'Valor del abono',
            prefixText: '\$ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final cantidad = double.tryParse(
                controller.text.replaceAll('.', '').replaceAll(',', '.'),
              );

              if (cantidad == null || cantidad <= 0) return;

              setState(() {
                metas[indice]['ahorrado'] =
                    (metas[indice]['ahorrado'] as num).toDouble() +
                    cantidad;
              });

              await _guardarMetas();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Guardar abono'),
          ),
        ],
      ),
    );

    controller.dispose();
  }
  Future<void> _editarMeta(int indice) async {
  final meta = metas[indice];

  final nombreController = TextEditingController(
    text: meta['nombre'],
  );

  final valorController = TextEditingController(
    text: (meta['objetivo'] as num).toStringAsFixed(0),
  );

  DateTime fecha = DateTime.parse(meta['fecha']);

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, actualizar) {
          return AlertDialog(
            title: const Text('Editar meta'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la meta',
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: valorController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FormatoMiles()],
                    decoration: const InputDecoration(
                      labelText: 'Valor objetivo',
                      prefixText: '\$ ',
                    ),
                  ),
                  const SizedBox(height: 15),
                  ListTile(
                    title: const Text('Fecha límite'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(fecha),
                    ),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final seleccion = await showDatePicker(
                        context: context,
                        initialDate: fecha,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );

                      if (seleccion != null) {
                        actualizar(() {
                          fecha = seleccion;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () async {
                  final nuevoValor = double.tryParse(
                    valorController.text.replaceAll('.', ''),
                  );

                  if (nombreController.text.trim().isEmpty ||
                      nuevoValor == null ||
                      nuevoValor <= 0) {
                    return;
                  }

                  setState(() {
                    metas[indice]['nombre'] =
                        nombreController.text.trim();

                    metas[indice]['objetivo'] = nuevoValor;
                    metas[indice]['fecha'] =
                        fecha.toIso8601String();
                  });

                  await _guardarMetas();

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                },
                child: const Text('Guardar cambios'),
              ),
            ],
          );
        },
      );
    },
  );

  nombreController.dispose();
  valorController.dispose();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis metas de ahorro'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _crearMeta,
        icon: const Icon(Icons.add),
        label: const Text('Nueva meta'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: metas.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.flag_outlined,
                      size: 65,
                      color: Color(0xFF00C9A7),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Todavía no tienes metas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Crea tu primera meta y comienza a ahorrar.',
                      style: TextStyle(color: Colors.grey.shade400),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: metas.length,
                itemBuilder: (context, indice) {
                  final meta = metas[indice];
                  final objetivo = (meta['objetivo'] as num).toDouble();
                  final ahorrado = (meta['ahorrado'] as num).toDouble();

                  final progreso = objetivo > 0
                      ? (ahorrado / objetivo).clamp(0.0, 1.0)
                      : 0.0;

                  final restante = (objetivo - ahorrado).clamp(
                    0.0,
                    objetivo,
                  );

                  final cumplida = ahorrado >= objetivo;

                  return Card(
                    color: const Color(0xFF151C31),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.flag,
                                color: Color(0xFF00C9A7),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  meta['nombre'],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Editar meta',
                                onPressed: () => _editarMeta(indice),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFF00C9A7),
                                ),
                              ),
                              IconButton(
  tooltip: 'Eliminar meta',
  onPressed: () async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar meta'),
        content: Text(
          '¿Estás seguro de que deseas eliminar la meta "${meta['nombre']}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Sí, eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() {
      metas.removeAt(indice);
    });

    await _guardarMetas();
  },
  icon: const Icon(
    Icons.delete_outline,
    color: Colors.white70,
  ),
),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Ahorrado: \$${NumberFormat('#,##0', 'es_CO').format(ahorrado)}',
                          ),
                          Text(
                            'Objetivo: \$${NumberFormat('#,##0', 'es_CO').format(objetivo)}',
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: progreso,
                            minHeight: 10,
                            backgroundColor: Colors.white12,
                            color: const Color(0xFF00C9A7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 8),
                          Text('${(progreso * 100).toStringAsFixed(1)}% cumplido'),
                          Text(
                            cumplida
                                ? '¡Meta cumplida!'
                                : 'Te faltan \$${NumberFormat('#,##0', 'es_CO').format(restante)}',
                            style: TextStyle(
                              color: cumplida
                                  ? Colors.green
                                  : const Color(0xFF00C9A7),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Fecha límite: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(meta['fecha']))}',
                            style: TextStyle(color: Colors.grey.shade400),
                          ),
                          const SizedBox(height: 12),
                          if (!cumplida)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => _registrarAbono(indice),
                                icon: const Icon(Icons.add),
                                label: const Text('Registrar abono'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class DineroPage extends StatefulWidget {
  const DineroPage({super.key});

  @override
  State<DineroPage> createState() => _DineroPageState();
}

class _DineroPageState extends State<DineroPage> {
  List<Map<String, dynamic>> ingresos = [];
  List<Map<String, dynamic>> gastos = [];
  String filtroGastos = 'todos';

  final List<String> ingresosBase = [
    'Sueldo',
    'Honorarios',
    'Negocio',
    'Otros ingresos',
  ];

  final List<String> gastosBase = [
    'Arriendo',
    'Transporte',
    'Alimentación',
    'Servicios',
    'Mercado',
    'Gasolina',
    'Salud',
    'Educación',
    'Deudas',
    'Entretenimiento',
    'Otros gastos',
  ];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
  final prefs = await SharedPreferences.getInstance();

  final ingresosGuardados =
      prefs.getStringList('lista_ingresos') ?? [];

  final gastosGuardados =
      prefs.getStringList('lista_gastos') ?? [];

  List<Map<String, dynamic>> convertirLista(List<String> datos) {
    return datos.map((item) {
      try {
        if (item.trim().startsWith('{')) {
          final mapa = Map<String, dynamic>.from(jsonDecode(item));
          mapa['valor'] = (mapa['valor'] as num).toDouble();
          mapa['pagado'] ??= false;
          mapa['fechaPago'] ??= '';
          return mapa;
        }

        final partes = item.split('|');

        return {
          'nombre': partes[0],
          'valor': double.tryParse(partes[1]) ?? 0,
          'pagado': false,
          'fechaPago': '',
        };
      } catch (_) {
        return <String, dynamic>{};
      }
    }).where((item) => item.isNotEmpty).toList();
  }

  setState(() {
    ingresos = convertirLista(ingresosGuardados);
    gastos = convertirLista(gastosGuardados);
  });
}

  Future<void> _guardarDatos() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setStringList(
    'lista_ingresos',
    ingresos.map((item) => jsonEncode(item)).toList(),
  );

  await prefs.setStringList(
    'lista_gastos',
    gastos.map((item) => jsonEncode(item)).toList(),
  );
}

  double _total(List<Map<String, dynamic>> lista) {
    return lista.fold(
      0,
      (total, item) => total + (item['valor'] as double),
    );
  }

  
void _mostrarFormulario({
  required bool esIngreso,
  String? nombreInicial,
}) {
  final nombreController =
      TextEditingController(text: nombreInicial ?? '');

  final valorController = TextEditingController();

  DateTime? fechaPagoSeleccionada;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, actualizarDialogo) {
          return AlertDialog(
            title: Text(
              esIngreso ? 'Nuevo ingreso' : 'Nuevo gasto',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    hintText: 'Ej: Sueldo',
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: valorController,
                  inputFormatters: [
                    FormatoMiles(),
                  ],
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Valor',
                    prefixText: '\$ ',
                  ),
                ),

                if (!esIngreso) ...[
                  const SizedBox(height: 15),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_month),
                    title: const Text('Fecha de pago'),
                    subtitle: Text(
                      fechaPagoSeleccionada == null
                          ? 'Seleccionar fecha'
                          : '${fechaPagoSeleccionada!.day.toString().padLeft(2, '0')}/${fechaPagoSeleccionada!.month.toString().padLeft(2, '0')}/${fechaPagoSeleccionada!.year}',
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final fecha = await showDatePicker(
                        context: context,
                        initialDate:
                            fechaPagoSeleccionada ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );

                      if (fecha != null) {
                        actualizarDialogo(() {
                          fechaPagoSeleccionada = fecha;
                        });
                      }
                    },
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () async {
                  final nombre =
                      nombreController.text.trim();

                  final valor = double.tryParse(
                    valorController.text
                        .replaceAll('.', '')
                        .replaceAll(',', '.'),
                  );

                  if (nombre.isEmpty ||
                      valor == null ||
                      valor <= 0) {
                    return;
                  }

                  setState(() {
                    final nuevo = {
  'nombre': nombre,
  'valor': valor,
  'pagado': false,
  'fechaPago': esIngreso
      ? ''
      : fechaPagoSeleccionada == null
          ? ''
          : '${fechaPagoSeleccionada!.day.toString().padLeft(2, '0')}/${fechaPagoSeleccionada!.month.toString().padLeft(2, '0')}/${fechaPagoSeleccionada!.year}',
  'fechaVencimiento': esIngreso
      ? ''
      : fechaPagoSeleccionada == null
          ? ''
          : '${fechaPagoSeleccionada!.day.toString().padLeft(2, '0')}/${fechaPagoSeleccionada!.month.toString().padLeft(2, '0')}/${fechaPagoSeleccionada!.year}',
};

                    if (esIngreso) {
                      ingresos.add(nuevo);
                    } else {
                      gastos.add(nuevo);
                    }
                  });

                  await _guardarDatos();

                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      );
    },
  );
}

  
  void _editarMovimiento({
    required bool esIngreso,
    required int indice,
  }) {
    final lista = esIngreso ? ingresos : gastos;
    final item = lista[indice];

    final nombreController =
        TextEditingController(text: item['nombre']);

    final valorController = TextEditingController(
      text: (item['valor'] as double).toStringAsFixed(0),
    );

    DateTime? fechaSeleccionada;

    if (!esIngreso) {
      final fechaGuardada =
          (item['fechaVencimiento'] ?? '').toString();

      if (fechaGuardada.isNotEmpty) {
        final partes = fechaGuardada.split('/');
        if (partes.length == 3) {
          fechaSeleccionada = DateTime(
            int.parse(partes[2]),
            int.parse(partes[1]),
            int.parse(partes[0]),
          );
        }
      } else if (!(item['pagado'] ?? false)) {
        final fechaAnterior =
            (item['fechaPago'] ?? '').toString();

        if (fechaAnterior.isNotEmpty) {
          final partes = fechaAnterior.split('/');
          if (partes.length == 3) {
            fechaSeleccionada = DateTime(
              int.parse(partes[2]),
              int.parse(partes[1]),
              int.parse(partes[0]),
            );
          }
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, actualizarDialogo) {
            return AlertDialog(
              title: Text(
                esIngreso ? 'Editar ingreso' : 'Editar gasto',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: valorController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor',
                        prefixText: '\$ ',
                      ),
                    ),
                    if (!esIngreso) ...[
                      const SizedBox(height: 15),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Fecha programada de pago'),
                        subtitle: Text(
                          fechaSeleccionada == null
                              ? 'Sin fecha'
                              : '${fechaSeleccionada!.day.toString().padLeft(2, '0')}/${fechaSeleccionada!.month.toString().padLeft(2, '0')}/${fechaSeleccionada!.year}',
                        ),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: () async {
                          final fecha = await showDatePicker(
                            context: context,
                            initialDate:
                                fechaSeleccionada ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (fecha != null) {
                            actualizarDialogo(() {
                              fechaSeleccionada = fecha;
                            });
                          }
                        },
                      ),
                      TextButton(
                        onPressed: () {
                          actualizarDialogo(() {
                            fechaSeleccionada = null;
                          });
                        },
                        child: const Text('Quitar fecha'),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final nombre =
                        nombreController.text.trim();

                    final valor = double.tryParse(
                      valorController.text
                          .replaceAll('.', '')
                          .replaceAll(',', '.'),
                    );

                    if (nombre.isEmpty ||
                        valor == null ||
                        valor <= 0) {
                      return;
                    }

                    setState(() {
                      item['nombre'] = nombre;
                      item['valor'] = valor;

                      if (!esIngreso) {
                        item['fechaVencimiento'] =
                            fechaSeleccionada == null
                                ? ''
                                : '${fechaSeleccionada!.day.toString().padLeft(2, '0')}/${fechaSeleccionada!.month.toString().padLeft(2, '0')}/${fechaSeleccionada!.year}';
                      }
                    });

                    await _guardarDatos();

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Guardar cambios'),
                ),
              ],
            );
          },
        );
      },
    );
  }


  Future<void> _eliminar({
  required bool esIngreso,
  required int indice,
}) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirmar eliminación'),
      content: Text(
        '¿Está seguro de que desea eliminar este ${esIngreso ? 'ingreso' : 'gasto'}?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Eliminar'),
        ),
      ],
    ),
  );

  if (confirmar != true) return;

  setState(() {
    if (esIngreso) {
      ingresos.removeAt(indice);
    } else {
      gastos.removeAt(indice);
    }
  });

  await _guardarDatos();
}
    void _mostrarNota({required int indice}) {
    final controlador = TextEditingController(
      text: (gastos[indice]['nota'] ?? '').toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nota del gasto'),
        content: TextField(
          controller: controlador,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Escribe una nota para este gasto...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                gastos[indice]['nota'] = controlador.text.trim();
              });

              await _guardarDatos();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }

              controlador.dispose();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalIngresos = _total(ingresos);
    final totalGastos = _total(gastos);
    final disponible = totalIngresos - totalGastos;

    final pendientes = gastos.where((item) => !(item['pagado'] ?? false) && !_estaVencido(item)).length;
    final pagados = gastos.where((item) => (item['pagado'] ?? false)).length;
    final vencidos = gastos.where((item) => _estaVencido(item)).length;
    final totalMovimientosGastos = gastos.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi dinero',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                'Mi dinero 💰',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Organiza tus ingresos y gastos de forma sencilla.',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00C9A7),
                      Color(0xFF087F8C),
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dinero disponible',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${NumberFormat('#,##0', 'es_CO').format(disponible)}',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: _resumen(
                      'Ingresos',
                      totalIngresos,
                      Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _resumen(
                      'Gastos',
                      totalGastos,
                      Icons.arrow_upward,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              _tituloSeccion(
                'Ingresos',
                Icons.account_balance_wallet_outlined,
              ),

              const SizedBox(height: 12),

              _listaMovimientos(
                lista: ingresos,
                esIngreso: true,
              ),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: () {
                  _mostrarFormulario(
                    esIngreso: true,
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Crear ingreso'),
              ),

              const SizedBox(height: 30),

              Row(
  children: [
    const Icon(
      Icons.money_off,
      color: Color(0xFF00C9A7),
      size: 26,
    ),
    const SizedBox(width: 10),
    const Text(
      'Gastos',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: Text(
        '(${filtroGastos == 'pendientes' ? 'Pendientes' : filtroGastos == 'pagados' ? 'Pagados' : 'Total'}: \$${NumberFormat('#,##0', 'es_CO').format(filtroGastos == 'pendientes' ? gastos.where((e) => !(e['pagado'] ?? false)).fold<double>(0, (s, e) => s + (e['valor'] as num).toDouble()) : filtroGastos == 'pagados' ? gastos.where((e) => (e['pagado'] ?? false)).fold<double>(0, (s, e) => s + (e['valor'] as num).toDouble()) : totalGastos)})',
        style: const TextStyle(
          fontSize: 12,
          color: Colors.grey,
          fontWeight: FontWeight.w600,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ],
),

              const SizedBox(height: 12),
              Row(
  children: [
    Expanded(
      child: _contadorGastos(
        'Pendientes',
        pendientes,
        Colors.orange,
        filtroGastos == 'pendientes',
        () {
          setState(() {
            filtroGastos = 'pendientes';
          });
        },
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: _contadorGastos(
        'Pagados',
        pagados,
        Colors.green,
        filtroGastos == 'pagados',
        () {
          setState(() {
            filtroGastos = 'pagados';
          });
        },
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
  child: _contadorGastos(
    'Vencidos',
    vencidos,
    Colors.red,
    filtroGastos == 'vencidos',
    () {
      setState(() {
        filtroGastos = 'vencidos';
      });
    },
  ),
),
const SizedBox(width: 8),
    Expanded(
      child: _contadorGastos(
        'Total',
        totalMovimientosGastos,
        Colors.blue,
        filtroGastos == 'todos',
        () {
          setState(() {
            filtroGastos = 'todos';
          });
        },
      ),
    ),
  ],
),

const SizedBox(height: 15),

              _listaMovimientos(
  lista: filtroGastos == 'todos'
      ? gastos
      : gastos.where((item) {
          final estaPagado = item['pagado'] ?? false;
          if (filtroGastos == 'vencidos') {
            return _estaVencido(item);
          }
          if (filtroGastos == 'pagados') {
            return estaPagado;
          }

          return !estaPagado && !_estaVencido(item);
        }).toList(),
  esIngreso: false,
),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: () {
                  _mostrarFormulario(
                    esIngreso: false,
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Crear gasto'),
              ),

              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF151C31),
                  borderRadius:
                      BorderRadius.circular(18),
                ),
                child: const Text(
                  '💡 Consejo: primero registra tus ingresos y después agrega tus gastos. Así podrás saber cuánto dinero realmente tienes disponible.',
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contadorGastos(
  String titulo,
  int cantidad,
  Color color,
  bool seleccionado,
  VoidCallback alPresionar,
) {
  return GestureDetector(
    onTap: alPresionar,
    child: Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF151C31),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: seleccionado ? color : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            titulo,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            cantidad.toString(),
            style: TextStyle(
              color: color,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _resumen(
    String titulo,
    double valor,
    IconData icono,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151C31),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: const Color(0xFF00C9A7),
          ),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: TextStyle(
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${NumberFormat('#,##0', 'es_CO').format(valor)}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tituloSeccion(
    String titulo,
    IconData icono,
  ) {
    return Row(
      children: [
        Icon(
          icono,
          color: const Color(0xFF00C9A7),
        ),
        const SizedBox(width: 10),
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

 Future<void> _mostrarAlerta({
  required int indice,
}) async {
  final gasto = gastos[indice];

  final fecha = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime.now(),
    lastDate: DateTime(2100),
  );

  if (fecha == null) return;

  if (!mounted) return;

  final hora = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
  );

  if (hora == null) return;

  if (!mounted) return;

  int diasAntes = 0;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('🔔 Alerta del gasto'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  gasto['nombre'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  'Aviso: ${fecha.day}/${fecha.month}/${fecha.year} '
                  'a las ${hora.format(context)}',
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<int>(
                  value: diasAntes,
                  decoration: const InputDecoration(
                    labelText: 'Avisar con anticipación',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 0,
                      child: Text('El mismo día'),
                    ),
                    DropdownMenuItem(
                      value: 1,
                      child: Text('1 día antes'),
                    ),
                    DropdownMenuItem(
                      value: 3,
                      child: Text('3 días antes'),
                    ),
                    DropdownMenuItem(
                      value: 7,
                      child: Text('7 días antes'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setDialogState(() {
                        diasAntes = valor;
                      });
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Guardar alerta'),
              ),
            ],
          );
        },
      );
    },
  );

  if (!mounted) return;

  setState(() {
    gasto['alertaFecha'] =
        '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';

    gasto['alertaHora'] =
        '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}';

    gasto['alertaDiasAntes'] = diasAntes;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('🔔 Alerta creada correctamente'),
    ),
  );
} 

  Future<void> _cambiarEstadoPago(int indice) async {
  setState(() {
    final ahora = DateTime.now();

    if (!(gastos[indice]['pagado'] ?? false)) {
      gastos[indice]['pagado'] = true;
      gastos[indice]['fechaPago'] =
          '${ahora.day.toString().padLeft(2, '0')}/${ahora.month.toString().padLeft(2, '0')}/${ahora.year}';
    } else {
      gastos[indice]['pagado'] = false;
      gastos[indice]['fechaPago'] = '';
    }
  });

  await _guardarDatos();
}

bool _estaVencido(Map<String, dynamic> item) {
  if (item['pagado'] == true) return false;

  final fecha =
      (item['fechaVencimiento'] ?? '').toString();

  if (fecha.isEmpty) return false;

  return _calcularDias(fecha).startsWith('-');
}


 String _calcularDias(String fecha) {
  final partes = fecha.split('/');
  if (partes.length != 3) return '';

  final f = DateTime(
    int.parse(partes[2]),
    int.parse(partes[1]),
    int.parse(partes[0]),
  );

  final ahora = DateTime.now();
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  final diferencia = f.difference(hoy).inDays;

  if (diferencia > 0) return '$diferencia días';
  if (diferencia == 0) return 'Hoy';
  return '$diferencia días';
} 
  Future<void> _mostrarNotaMovimiento({
  required bool esIngreso,
  required int indice,
}) async {
  final lista = esIngreso ? ingresos : gastos;

  if (indice < 0 || indice >= lista.length) return;

  final controlador = TextEditingController(
    text: (lista[indice]['nota'] ?? '').toString(),
  );

  await showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Nota del movimiento ☁️'),
      content: TextField(
        controller: controlador,
        maxLines: 5,
        decoration: const InputDecoration(
          hintText: 'Escribe una nota o descripción...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
          },
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            setState(() {
              lista[indice]['nota'] = controlador.text.trim();
            });

            await _guardarDatos();

            if (dialogContext.mounted) {
              Navigator.pop(dialogContext);
            }
          },
          child: const Text('Guardar nota'),
        ),
      ],
    ),
  );

  controlador.dispose();
}
    Widget _listaMovimientos({
    required List<Map<String, dynamic>> lista,
    required bool esIngreso,
  }) {
    if (lista.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF151C31),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          esIngreso
              ? 'Todavía no tienes ingresos registrados.'
              : 'Todavía no tienes gastos registrados.',
          style: TextStyle(color: Colors.grey.shade400),
        ),
      );
    }

    return Column(
      children: List.generate(lista.length, (indice) {
        final item = lista[indice];
        final fechaVencimiento =
    (item['fechaVencimiento'] ?? '').toString();

final estaPagado = item['pagado'] == true;

final diasTexto = fechaVencimiento.isEmpty
    ? ''
    : _calcularDias(fechaVencimiento);

final estaVencido = !esIngreso &&
    !estaPagado &&
    diasTexto.startsWith('-');

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          decoration: BoxDecoration(
            color: estaVencido
            ? const Color(0xFF5B1B1B)
            : const Color(0xFF151C31),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    esIngreso
                        ? Icons.add_circle_outline
                        : Icons.remove_circle_outline,
                    color: const Color(0xFF00C9A7),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item['nombre'],
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '\$${NumberFormat('#,##0', 'es_CO').format(item['valor'])}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Editar',
                    onPressed: () {
                      _editarMovimiento(
                        esIngreso: esIngreso,
                        indice: indice,
                      );
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 21,
                    ),
                  ),
                  if (!esIngreso)
                    IconButton(
                      tooltip: 'Notas del gasto',
                      onPressed: () {
                        _mostrarNota(indice: indice);
                      },
                      icon: Icon(
                        (item['nota'] ?? '').toString().trim().isNotEmpty
                            ? Icons.cloud
                            : Icons.cloud_outlined,
                        color: (item['nota'] ?? '').toString().trim().isNotEmpty
                            ? Colors.cyanAccent
                            : Colors.white70,
                         size: 23,
                      ),
                   ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!esIngreso)
                    TextButton.icon(
                      onPressed: () {
                        _cambiarEstadoPago(gastos.indexOf(item));
                      },
                      icon: Icon(
                        (item['pagado'] ?? false)
                            ? Icons.check_circle
                            : Icons.pending_outlined,
                        color: (item['pagado'] ?? false)
                            ? Colors.green
                            : Colors.orange,
                      ),
                      


label: Text(
  (item['pagado'] ?? false)
      ? 'Pagado${(item['fechaPago'] ?? '').toString().isNotEmpty ? ' • ${item['fechaPago']}' : ''}${(item['fechaVencimiento'] ?? '').toString().isNotEmpty ? '\nVencía: ${item['fechaVencimiento']} • ${_calcularDias(item['fechaVencimiento'])}' : ''}'
      : 'Pendiente${(item['fechaVencimiento'] ?? item['fechaPago'] ?? '').toString().isNotEmpty ? ' • ${item['fechaVencimiento'] ?? item['fechaPago']} • ${_calcularDias(item['fechaVencimiento'] ?? item['fechaPago'])}' : ''}',
  style: TextStyle(
    color: (item['pagado'] ?? false)
        ? Colors.green
        : Colors.orange,
  ),
),

                      

                    ),
                  if (!esIngreso)
                    IconButton(
                      tooltip: 'Crear alerta',
                      onPressed: () {
                        _mostrarAlerta(indice: indice);
                      },
                      icon: const Icon(
                        Icons.notifications_none_outlined,
                        size: 22,
                      ),
                    ),
                  IconButton(
                    tooltip: 'Eliminar',
                    onPressed: () {
                      _eliminar(
                        esIngreso: esIngreso,
                        indice: indice,
                      );
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 21,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

 } 
Widget _opcion(
  BuildContext context,
  IconData icono,
  String titulo,
  String descripcion,
) {
  return InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () {
      if (titulo == 'Organizar mi dinero') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DineroPage(),
          ),
        );
      } else if (titulo == 'Crear mi primer hábito') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HabitosPage(),
          ),
        );
      } else if (titulo == 'Crear una meta' || titulo == 'Metas') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MetasPage(),
          ),
        );
      }
    },
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF151C31),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icono,
            color: const Color(0xFF00C9A7),
            size: 32,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  descripcion,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}



class VencidosPage extends StatefulWidget {
  const VencidosPage({super.key});

  @override
  State<VencidosPage> createState() => _VencidosPageState();
}

class _VencidosPageState extends State<VencidosPage> {
  List<Map<String, dynamic>> vencidos = [];

  @override
  void initState() {
    super.initState();
    _cargarVencidos();
  }

  Future<void> _cargarVencidos() async {
    final prefs = await SharedPreferences.getInstance();
    final datos = prefs.getStringList('lista_gastos') ?? [];

    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    final lista = <Map<String, dynamic>>[];

    for (final dato in datos) {
      try {
        final item = Map<String, dynamic>.from(jsonDecode(dato));

        if (item['pagado'] == true) continue;

        final fecha = (item['fechaVencimiento'] ?? '').toString();
        final partes = fecha.split('/');

        if (partes.length != 3) continue;

        final vencimiento = DateTime(
          int.parse(partes[2]),
          int.parse(partes[1]),
          int.parse(partes[0]),
        );

        if (vencimiento.isBefore(hoy)) {
          lista.add(item);
        }
      } catch (_) {}
    }

    if (!mounted) return;

    setState(() {
      vencidos = lista;
    });
  }

  Future<void> _marcarPagado(int indice) async {
    final prefs = await SharedPreferences.getInstance();
    final datos = prefs.getStringList('lista_gastos') ?? [];

    for (int i = 0; i < datos.length; i++) {
      final item = Map<String, dynamic>.from(jsonDecode(datos[i]));

      if (item['nombre'] == vencidos[indice]['nombre'] &&
          item['fechaVencimiento'] ==
              vencidos[indice]['fechaVencimiento'] &&
          item['valor'] == vencidos[indice]['valor'] &&
          item['pagado'] != true) {
        final ahora = DateTime.now();

        item['pagado'] = true;
        item['fechaPago'] =
            '${ahora.day.toString().padLeft(2, '0')}/${ahora.month.toString().padLeft(2, '0')}/${ahora.year}';

        datos[i] = jsonEncode(item);
        break;
      }
    }

    await prefs.setStringList('lista_gastos', datos);
    await _cargarVencidos();
  }

  @override
  Widget build(BuildContext context) {
    final total = vencidos.fold<double>(
      0,
      (suma, item) => suma + ((item['valor'] as num?)?.toDouble() ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos vencidos'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _cargarVencidos,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF5B1B1B),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total pendiente vencido',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${NumberFormat('#,##0', 'es_CO').format(total)}',
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${vencidos.length} gastos vencidos'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (vencidos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 55,
                    ),
                    SizedBox(height: 12),
                    Text(
                      '¡Excelente!',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('No tienes gastos vencidos.'),
                  ],
                ),
              ),

            ...List.generate(vencidos.length, (indice) {
              final item = vencidos[indice];
              final partes =
                  item['fechaVencimiento'].toString().split('/');

              final fecha = DateTime(
                int.parse(partes[2]),
                int.parse(partes[1]),
                int.parse(partes[0]),
              );

              final hoy = DateTime.now();
              final dias = DateTime(hoy.year, hoy.month, hoy.day)
                  .difference(fecha)
                  .inDays;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF151C31),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.red.shade900,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['nombre'].toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${NumberFormat('#,##0', 'es_CO').format((item['valor'] as num).toDouble())}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Venció: ${item['fechaVencimiento']} • Hace $dias días',
                      style: const TextStyle(
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () => _marcarPagado(indice),
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Marcar pagado'),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class HabitosPage extends StatefulWidget {
  const HabitosPage({super.key});

  @override
  State<HabitosPage> createState() => _HabitosPageState();
}

class _HabitosPageState extends State<HabitosPage> {
  List<Map<String, dynamic>> habitos = [];

  @override
  void initState() {
    super.initState();
    _cargarHabitos();
  }

  Future<void> _cargarHabitos() async {
    final prefs = await SharedPreferences.getInstance();
    final datos = prefs.getStringList('lista_habitos') ?? [];

    setState(() {
      habitos = datos.map((item) {
        final partes = item.split('|');
        return {
          'nombre': partes[0],
          'completado': partes.length > 1 && partes[1] == '1',
        };
      }).toList();
    });
  }

  Future<void> _guardarHabitos() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'lista_habitos',
      habitos.map((h) =>
        '${h['nombre']}|${h['completado'] == true ? '1' : '0'}'
      ).toList(),
    );
  }

  void _crearHabito() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Crear mi hábito'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nombre del hábito',
            hintText: 'Ej: Ahorrar todos los días',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final nombre = controller.text.trim();

              if (nombre.isEmpty) return;

              setState(() {
                habitos.add({
                  'nombre': nombre,
                  'completado': false,
                });
              });

              await _guardarHabitos();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Guardar hábito'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completados =
        habitos.where((h) => h['completado'] == true).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis hábitos'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _crearHabito,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo hábito'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Construye buenos hábitos 🌱',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Pequeñas acciones diarias construyen grandes resultados.',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 25),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00C9A7),
                      Color(0xFF087F8C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Hábitos completados: $completados de ${habitos.length}',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Mi lista de hábitos',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: habitos.isEmpty
                    ? Center(
                        child: Text(
                          'Todavía no tienes hábitos.\nPulsa “Nuevo hábito” para comenzar.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: habitos.length,
                        itemBuilder: (context, index) {
                          final habito = habitos[index];

                          return Card(
                            color: const Color(0xFF151C31),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: CheckboxListTile(
                              value: habito['completado'],
                              activeColor: const Color(0xFF00C9A7),
                              title: Text(
                                habito['nombre'],
                                style: TextStyle(
                                  decoration:
                                      habito['completado'] == true
                                          ? TextDecoration.lineThrough
                                          : null,
                                ),
                              ),
                              secondary: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  setState(() {
                                    habitos.removeAt(index);
                                  });
                                  await _guardarHabitos();
                                },
                              ),
                              onChanged: (valor) async {
                                setState(() {
                                  habito['completado'] = valor ?? false;
                                });
                                await _guardarHabitos();
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FormatoMiles extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String numeros = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (numeros.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final formato = NumberFormat('#,###', 'es_CO');
    final valor = formato.format(int.parse(numeros));

    return TextEditingValue(
      text: valor,
      selection: TextSelection.collapsed(offset: valor.length),
    );
  }
}
class HistorialMensualPage extends StatefulWidget {
  const HistorialMensualPage({super.key});

  @override
  State<HistorialMensualPage> createState() =>
      _HistorialMensualPageState();
}

class _HistorialMensualPageState
    extends State<HistorialMensualPage> {
  List<String> meses = [];

  @override
  void initState() {
    super.initState();
    _cargarMeses();
  }

  Future<void> _cargarMeses() async {
    final prefs = await SharedPreferences.getInstance();

    final lista = prefs.getKeys()
        .where((key) => key.startsWith('respaldo_'))
        .map((key) => key.replaceFirst('respaldo_', ''))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    if (mounted) {
      setState(() => meses = lista);
    }
  }

  Future<void> _verMes(String mes) async {
    final prefs = await SharedPreferences.getInstance();
    final contenido = prefs.getString('respaldo_$mes');

    if (contenido == null) return;

    final datos = jsonDecode(contenido) as Map<String, dynamic>;

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('Respaldo $mes')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: datos.entries.map((entrada) {
              final registros = entrada.value as List<dynamic>;

              return ExpansionTile(
                title: Text(
                  '${entrada.key} (${registros.length})',
                ),
                children: registros.map((registro) {
  Map<String, dynamic> dato = {};

  try {
    dato = jsonDecode(registro.toString())
        as Map<String, dynamic>;
  } catch (_) {
    return ListTile(
      title: Text(registro.toString()),
    );
  }

  final nombre = dato['nombre']?.toString() ?? 'Sin nombre';
  final valor = dato['valor'] ?? 0;
  final pagado = dato['pagado'] == true;
  final fechaPago = dato['fechaPago']?.toString() ?? '';
  final vencimiento =
      dato['fechaVencimiento']?.toString() ?? '';

  return Card(
    margin: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 5,
    ),
    child: ListTile(
      title: Text(
        nombre,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Valor: \$${valor.toString()}'),
          Text(pagado ? 'Estado: Pagado' : 'Estado: Pendiente'),
          if (fechaPago.isNotEmpty)
            Text('Fecha de pago: $fechaPago'),
          if (vencimiento.isNotEmpty)
            Text('Vencimiento: $vencimiento'),
        ],
      ),
      leading: Icon(
        pagado ? Icons.check_circle : Icons.pending_actions,
        color: pagado ? Colors.green : Colors.orange,
      ),
    ),
  );
}).toList(),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
  Future<void> _eliminarRespaldo(String mes) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Eliminar historial'),
      content: Text('¿Deseas eliminar el respaldo de $mes?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Eliminar'),
        ),
      ],
    ),
  );

  if (confirmar != true) return;

  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('respaldo_$mes');

  if (mounted) {
    setState(() => meses.remove(mes));
  }
  Future<void> _exportarRespaldoExcel(String mes) async {
  final prefs = await SharedPreferences.getInstance();
  final contenido = prefs.getString('respaldo_$mes');

  if (contenido == null) return;

  final datos = jsonDecode(contenido) as Map<String, dynamic>;
  final excel = Excel.createExcel();
  final hoja = excel['Respaldo'];

  final filas = <Map<String, String>>[];
  final columnas = <String>['Sección'];

  for (final entrada in datos.entries) {
    final registros = entrada.value as List<dynamic>;

    for (final registro in registros) {
      Map<String, dynamic> dato;

      try {
        dato = Map<String, dynamic>.from(
          jsonDecode(registro.toString()),
        );
      } catch (_) {
        dato = {'Registro': registro.toString()};
      }

      final fila = <String, String>{
        'Sección': entrada.key,
      };

      dato.forEach((clave, valor) {
        fila[clave] = valor?.toString() ?? '';
        if (!columnas.contains(clave)) {
          columnas.add(clave);
        }
      });

      filas.add(fila);
    }
  }

  hoja.appendRow(
    columnas.map((columna) => TextCellValue(columna)).toList(),
  );

  for (final fila in filas) {
    hoja.appendRow(
      columnas
          .map((columna) => TextCellValue(fila[columna] ?? ''))
          .toList(),
    );
  }

  final bytes = excel.encode();

  if (bytes == null) return;

  await FlutterFileSaver().writeFileAsBytes(
    fileName: 'respaldo_$mes.xlsx',
    bytes: Uint8List.fromList(bytes),
  );

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Respaldo exportado a Excel correctamente'),
    ),
  );
}
}
Future<void> _guardarRespaldoManual() async {
  final prefs = await SharedPreferences.getInstance();

  final fecha = DateFormat('yyyy-MM-dd_HH-mm-ss')
      .format(DateTime.now());

  final datos = {
    'ingresos': prefs.getStringList('lista_ingresos') ?? [],
    'gastos': prefs.getStringList('lista_gastos') ?? [],
    'metas': prefs.getStringList('mis_metas') ?? [],
    'metas_ahorro': prefs.getStringList('mis_metas_ahorro') ?? [],
    'habitos': prefs.getStringList('lista_habitos') ?? [],
  };

  await prefs.setString(
    'respaldo_$fecha',
    jsonEncode(datos),
  );
  await FlutterFileSaver().writeFileAsString(
  fileName: 'respaldo_$fecha.json',
  data: jsonEncode(datos),
);

  await _cargarMeses();

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Respaldo guardado correctamente'),
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial mensual'),
      ),
      body: Column(
  children: [
    Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _guardarRespaldoManual,
          icon: const Icon(Icons.save),
          label: const Text('Guardar respaldo ahora'),
        ),
      ),
    ),
    Expanded(
      child: meses.isEmpty
          ? const Center(
              child: Text('Todavía no hay respaldos mensuales'),
            )
          : ListView.builder(
              itemCount: meses.length,
              itemBuilder: (context, index) {
                final mes = meses[index];

                return ListTile(
  leading: const Icon(Icons.calendar_month),
  title: Text(mes),
  trailing: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.arrow_forward_ios),
      PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert),
        onSelected: (opcion) {
          if (opcion == 'eliminar') {
            _eliminarRespaldo(mes);
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'eliminar',
            child: Text('Eliminar historial'),
          ),
        ],
      ),
    ],
  ),
  onTap: () => _verMes(mes),
);
              },
            ),
         ),
       ],
     ),
   );
  }
}
