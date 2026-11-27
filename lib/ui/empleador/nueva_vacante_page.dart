import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/mock.dart';
import '../comunes/validadores.dart';

/// Formulario validado para publicar una vacante.
class NuevaVacantePage extends StatefulWidget {
  const NuevaVacantePage({super.key});

  @override
  State<NuevaVacantePage> createState() => _NuevaVacantePageState();
}

class _NuevaVacantePageState extends State<NuevaVacantePage> {
  static const _diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  static const _horas = [
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
  ];

  final _formulario = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _descripcion = TextEditingController();
  final _zona = TextEditingController(text: Mock.empleador.zona);
  final _pago = TextEditingController();
  final _requisitos = TextEditingController();

  late final List<DateTime> _fechas = List.generate(7, (i) {
    final hoy = DateTime.now();
    return DateTime(hoy.year, hoy.month, hoy.day + i + 1);
  });

  String? _categoria;
  int? _entrada = 8;
  int? _salida = 16;
  var _periodo = 'día';
  int? _fecha;
  var _puestos = 1;

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    _zona.dispose();
    _pago.dispose();
    _requisitos.dispose();
    super.dispose();
  }

  String _textoFecha(DateTime f) =>
      '${_diasSemana[f.weekday - 1]} ${f.day} ${_meses[f.month - 1]}';

  void _publicar() {
    final almacen = Almacen.instancia;
    final vacante = Vacante(
      id: 'n${DateTime.now().microsecondsSinceEpoch}',
      titulo: _titulo.text.trim(),
      categoria: _categoria!,
      empleador: Mock.empleador.nombre,
      zona: _zona.text.trim(),
      puestos: _puestos,
      pago: int.parse(_pago.text),
      periodoPago: _periodo,
      descripcion: _descripcion.text.trim(),
      fecha: _textoFecha(_fechas[_fecha!]),
      horario: '$_entrada:00 – $_salida:00',
      requisitos: _requisitos.text
          .split('\n')
          .map((r) => r.trim())
          .where((r) => r.isNotEmpty)
          .toList(),
    );
    almacen.publicar(vacante);
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('¡Publicada! Los trabajadores ya pueden verla.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    const espacio = SizedBox(height: JfrMedidas.e16);

    return Scaffold(
      appBar: const BarraJfr(titulo: 'Nueva vacante', mostrarLogo: false),
      body: Form(
        key: _formulario,
        child: ListView(
          padding: const EdgeInsets.all(JfrMedidas.e16),
          children: [
            Text(
              'Entre más claro el anuncio, mejores postulantes recibes.',
              style: textos.bodyLarge,
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('El trabajo', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e12),
            CampoTexto(
              etiqueta: 'Título de la vacante',
              pista: 'Ej. Ayudante de albañil para barda',
              controlador: _titulo,
              icono: Icons.title_rounded,
              validador: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Escribe un título.';
                if (t.length < 8) return 'Usa al menos 8 caracteres.';
                return null;
              },
            ),
            espacio,
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              autovalidateMode: AutovalidateMode.onUnfocus,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              dropdownColor: JfrColores.blanco,
              borderRadius: BorderRadius.circular(JfrMedidas.radioCampo),
              items: [
                for (final c in Mock.categorias.skip(1))
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _categoria = v),
              validator: (v) => v == null ? 'Elige una categoría.' : null,
            ),
            espacio,
            CampoTexto(
              etiqueta: 'Qué harán',
              pista: 'Describe las tareas, el lugar y lo que proporcionas.',
              controlador: _descripcion,
              lineas: 4,
              validador: (v) => (v?.trim().length ?? 0) < 20
                  ? 'Describe el trabajo con al menos 20 caracteres.'
                  : null,
            ),
            espacio,
            CampoTexto(
              etiqueta: 'Requisitos (opcional)',
              ayuda: 'Escribe uno por renglón.',
              controlador: _requisitos,
              lineas: 3,
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Cuándo y dónde', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e12),
            CampoTexto(
              etiqueta: 'Zona',
              pista: 'Colonia o alcaldía',
              controlador: _zona,
              icono: Icons.place_outlined,
              validador: Validar.requerido('la zona del trabajo'),
            ),
            espacio,
            FormField<int>(
              validator: (v) => v == null ? 'Elige el día del trabajo.' : null,
              onSaved: (v) => _fecha = v,
              builder: (campo) => _SelectorFecha(
                fechas: _fechas,
                texto: _textoFecha,
                seleccionada: campo.value,
                error: campo.errorText,
                alElegir: (i) {
                  campo.didChange(i);
                  campo.validate();
                },
              ),
            ),
            espacio,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SelectorHora(
                    etiqueta: 'Entrada',
                    valor: _entrada,
                    horas: _horas,
                    alCambiar: (h) => setState(() => _entrada = h),
                    validador: (h) => h == null ? 'Elige la hora.' : null,
                  ),
                ),
                const SizedBox(width: JfrMedidas.e12),
                Expanded(
                  child: _SelectorHora(
                    etiqueta: 'Salida',
                    valor: _salida,
                    horas: [..._horas, 21, 22],
                    alCambiar: (h) => setState(() => _salida = h),
                    validador: (h) {
                      if (h == null) return 'Elige la hora.';
                      if (_entrada != null && h <= _entrada!) {
                        return 'Debe ser después de la entrada.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Puestos y pago', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e12),
            FormField<int>(
              initialValue: 1,
              onSaved: (v) => _puestos = v ?? 1,
              builder: (campo) => _SelectorPuestos(
                valor: campo.value ?? 1,
                alCambiar: campo.didChange,
              ),
            ),
            espacio,
            CampoTexto(
              etiqueta: 'Pago',
              pista: 'Solo números, sin centavos',
              controlador: _pago,
              icono: Icons.payments_outlined,
              tipoTeclado: TextInputType.number,
              accionTeclado: TextInputAction.done,
              formateadores: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              validador: (v) {
                final pago = int.tryParse(v ?? '');
                if (pago == null) return 'Escribe cuánto vas a pagar.';
                if (pago < 100) return 'El pago mínimo es \$100.';
                return null;
              },
            ),
            const SizedBox(height: JfrMedidas.e12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'día',
                  label: Text('Por día'),
                  icon: Icon(Icons.today_outlined),
                ),
                ButtonSegment(
                  value: 'trabajo',
                  label: Text('Por trabajo'),
                  icon: Icon(Icons.task_alt_rounded),
                ),
              ],
              selected: {_periodo},
              onSelectionChanged: (s) => setState(() => _periodo = s.first),
            ),
            const SizedBox(height: JfrMedidas.e32),
            BotonSello(
              texto: 'Publicar vacante',
              icono: Icons.campaign_outlined,
              alPresionar: () {
                final estado = _formulario.currentState!;
                if (!estado.validate()) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Revisa los campos marcados en rojo.'),
                      ),
                    );
                  return;
                }
                estado.save();
                _publicar();
              },
            ),
            const SizedBox(height: JfrMedidas.e16),
          ],
        ),
      ),
    );
  }
}

class _SelectorFecha extends StatelessWidget {
  const _SelectorFecha({
    required this.fechas,
    required this.texto,
    required this.seleccionada,
    required this.error,
    required this.alElegir,
  });

  final List<DateTime> fechas;
  final String Function(DateTime) texto;
  final int? seleccionada;
  final String? error;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Día del trabajo', style: textos.labelMedium),
        const SizedBox(height: JfrMedidas.e8),
        Wrap(
          spacing: JfrMedidas.e8,
          children: [
            for (var i = 0; i < fechas.length; i++)
              ChoiceChip(
                label: Text(i == 0 ? 'Mañana' : texto(fechas[i])),
                selected: seleccionada == i,
                onSelected: (_) => alElegir(i),
              ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(
              left: JfrMedidas.e12,
              top: JfrMedidas.e4,
            ),
            child: Text(
              error!,
              style: textos.bodySmall?.copyWith(color: JfrColores.error),
            ),
          ),
      ],
    );
  }
}

class _SelectorHora extends StatelessWidget {
  const _SelectorHora({
    required this.etiqueta,
    required this.valor,
    required this.horas,
    required this.alCambiar,
    required this.validador,
  });

  final String etiqueta;
  final int? valor;
  final List<int> horas;
  final ValueChanged<int?> alCambiar;
  final FormFieldValidator<int> validador;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: valor,
      autovalidateMode: AutovalidateMode.onUnfocus,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixIcon: const Icon(Icons.schedule_rounded),
      ),
      dropdownColor: JfrColores.blanco,
      borderRadius: BorderRadius.circular(JfrMedidas.radioCampo),
      menuMaxHeight: 320,
      items: [
        for (final h in horas) DropdownMenuItem(value: h, child: Text('$h:00')),
      ],
      onChanged: alCambiar,
      validator: validador,
    );
  }
}

class _SelectorPuestos extends StatelessWidget {
  const _SelectorPuestos({required this.valor, required this.alCambiar});

  static const _maximo = 20;

  final int valor;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: JfrMedidas.e16,
        vertical: JfrMedidas.e4,
      ),
      decoration: BoxDecoration(
        color: JfrColores.blanco,
        borderRadius: BorderRadius.circular(JfrMedidas.radioCampo),
        border: Border.all(color: JfrColores.lineaSuave),
      ),
      child: Row(
        children: [
          const Icon(Icons.group_outlined, color: JfrColores.indigo),
          const SizedBox(width: JfrMedidas.e12),
          Expanded(child: Text('Puestos', style: textos.bodyLarge)),
          IconButton.outlined(
            tooltip: 'Quitar un puesto',
            onPressed: valor > 1 ? () => alCambiar(valor - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$valor',
              textAlign: TextAlign.center,
              style: context.jfr.cifra.copyWith(color: JfrColores.medianoche),
              semanticsLabel: '$valor puestos',
            ),
          ),
          IconButton.outlined(
            tooltip: 'Agregar un puesto',
            onPressed: valor < _maximo ? () => alCambiar(valor + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
