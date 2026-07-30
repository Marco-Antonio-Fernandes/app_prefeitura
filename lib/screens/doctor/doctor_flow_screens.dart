import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';

class PrescribeMedicationScreen extends StatefulWidget {
  const PrescribeMedicationScreen({super.key, this.showValidationDemo = false});

  final bool showValidationDemo;

  @override
  State<PrescribeMedicationScreen> createState() =>
      _PrescribeMedicationScreenState();
}

class _PrescribeMedicationScreenState extends State<PrescribeMedicationScreen> {
  String? _med;
  final _qty = TextEditingController(text: '1 comprimido');
  final _freq = TextEditingController(text: '8 em 8 horas');
  final _duration = TextEditingController(text: '7 dias');
  String _via = 'Oral';
  final _usage = TextEditingController(
    text: 'Após as refeições. Suspender se houver dor no estômago.',
  );

  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    if (widget.showValidationDemo) {
      _med = null;
      _qty.text = '0';
      _submitted = true;
    } else {
      _med = 'Ibuprofeno 600 mg';
    }
  }

  @override
  void dispose() {
    _qty.dispose();
    _freq.dispose();
    _duration.dispose();
    _usage.dispose();
    super.dispose();
  }

  bool get _medError => _submitted && (_med == null || _med!.isEmpty);
  bool get _qtyError {
    if (!_submitted) return false;
    final n = int.tryParse(_qty.text.replaceAll(RegExp(r'[^0-9]'), ''));
    return n == null || n <= 0 || _qty.text.trim() == '0';
  }

  bool get _usageOk => _usage.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final errors = [_medError, _qtyError].where((e) => e).length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text('Prescrever medicamento', style: AppTheme.titleStyle(size: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (errors > 0) ...[
            PvaiCard(
              color: const Color(0xFF2A1212),
              borderColor: AppTheme.danger.withValues(alpha: 0.5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, color: AppTheme.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Revise $errors campos obrigatórios.\n'
                      'Preencha os itens destacados para continuar.',
                      style: AppTheme.bodyStyle(size: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          const SectionLabel('Medicamento *'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _med,
            decoration: InputDecoration(
              hintText: 'Selecione o medicamento',
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
                borderSide: BorderSide(
                  color: _medError ? AppTheme.danger : AppTheme.border,
                  width: _medError ? 1.5 : 1,
                ),
              ),
            ),
            dropdownColor: AppTheme.surface,
            items: const [
              DropdownMenuItem(
                value: 'Ibuprofeno 600 mg',
                child: Text('Ibuprofeno 600 mg'),
              ),
              DropdownMenuItem(
                value: 'Ciclobenzaprina 5 mg',
                child: Text('Ciclobenzaprina 5 mg'),
              ),
              DropdownMenuItem(
                value: 'Dipirona 500 mg',
                child: Text('Dipirona 500 mg'),
              ),
            ],
            onChanged: (v) => setState(() => _med = v),
          ),
          if (_medError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Campo obrigatório',
                style: AppTheme.bodyStyle(color: AppTheme.danger, size: 13),
              ),
            ),
          const SizedBox(height: 16),
          const SectionLabel('Quantidade *'),
          const SizedBox(height: 8),
          TextField(
            controller: _qty,
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
                borderSide: BorderSide(
                  color: _qtyError ? AppTheme.danger : AppTheme.border,
                  width: _qtyError ? 1.5 : 1,
                ),
              ),
            ),
          ),
          if (_qtyError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Informe um valor maior que zero',
                style: AppTheme.bodyStyle(color: AppTheme.danger, size: 13),
              ),
            ),
          const SizedBox(height: 16),
          const SectionLabel('Frequência *'),
          const SizedBox(height: 8),
          TextField(controller: _freq),
          const SizedBox(height: 16),
          const SectionLabel('Duração'),
          const SizedBox(height: 8),
          TextField(controller: _duration),
          const SizedBox(height: 16),
          const SectionLabel('Via'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _via,
            dropdownColor: AppTheme.surface,
            items: const [
              DropdownMenuItem(value: 'Oral', child: Text('Oral')),
              DropdownMenuItem(value: 'Tópica', child: Text('Tópica')),
              DropdownMenuItem(value: 'Injetável', child: Text('Injetável')),
            ],
            onChanged: (v) => setState(() => _via = v ?? 'Oral'),
          ),
          const SizedBox(height: 16),
          const SectionLabel('Modo de uso / observações'),
          const SizedBox(height: 8),
          TextField(
            controller: _usage,
            maxLines: 3,
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
                borderSide: BorderSide(
                  color: _usageOk ? AppTheme.stable : AppTheme.border,
                  width: _usageOk ? 1.5 : 1,
                ),
              ),
            ),
          ),
          if (_usageOk)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.stable, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Tudo certo',
                    style: AppTheme.bodyStyle(color: AppTheme.stable, size: 13),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                setState(() => _submitted = true);
                if (_medError || _qtyError) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Medicamento adicionado (demo).')),
                );
                context.pop();
              },
              child: const Text('Adicionar à prescrição'),
            ),
          ),
        ],
      ),
    );
  }
}

class RequestExamsScreen extends StatefulWidget {
  const RequestExamsScreen({super.key});

  @override
  State<RequestExamsScreen> createState() => _RequestExamsScreenState();
}

class _RequestExamsScreenState extends State<RequestExamsScreen> {
  static const _options = [
    'Raio-X lombar',
    'Hemograma',
    'Ressonância',
    'Ultrassom',
    'Glicemia',
  ];
  final Set<String> _selected = {'Raio-X lombar', 'Hemograma'};
  final _note = TextEditingController(
    text: 'Investigar lombalgia mecânica há 3 meses.',
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Solicitar exames', style: AppTheme.titleStyle(size: 20)),
            Text(
              'Marina Souza',
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const SectionLabel('Exames a pedir'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._options.map((o) {
                final selected = _selected.contains(o);
                return FilterChip(
                  label: Text(o),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selected.add(o);
                      } else {
                        _selected.remove(o);
                      }
                    });
                  },
                  selectedColor: AppTheme.brand,
                  backgroundColor: AppTheme.surface,
                  side: BorderSide(
                    color: selected ? AppTheme.brand : AppTheme.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppTheme.ink,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16, color: AppTheme.brand),
                label: const Text('+ Outro'),
                onPressed: () {},
                backgroundColor: AppTheme.surface,
                side: const BorderSide(color: AppTheme.border),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionLabel('Observação para o laboratório'),
          const SizedBox(height: 8),
          TextField(controller: _note, maxLines: 3),
          const SizedBox(height: 16),
          PvaiCard(
            color: AppTheme.brand.withValues(alpha: 0.12),
            borderColor: AppTheme.brand.withValues(alpha: 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Entregar no',
                  style: AppTheme.labelStyle(color: AppTheme.brand),
                ),
                const SizedBox(height: 6),
                Text(
                  'Retorno · a agendar',
                  style: AppTheme.titleStyle(size: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  'O paciente anexa os resultados e eles ficam vinculados ao retorno.',
                  style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${_selected.length} exames solicitados (demo).',
                          ),
                        ),
                      );
                      context.pop();
                    },
              child: Text('Solicitar ${_selected.length} exames'),
            ),
          ),
        ],
      ),
    );
  }
}

class ScheduleReturnScreen extends StatefulWidget {
  const ScheduleReturnScreen({super.key});

  @override
  State<ScheduleReturnScreen> createState() => _ScheduleReturnScreenState();
}

class _ScheduleReturnScreenState extends State<ScheduleReturnScreen> {
  bool _inPerson = true;
  DateTime _date = DateTime(2026, 8, 5);
  TimeOfDay _time = const TimeOfDay(hour: 14, minute: 30);

  String get _dateLabel =>
      '${_date.day.toString().padLeft(2, '0')}/'
      '${_date.month.toString().padLeft(2, '0')}/'
      '${_date.year}';

  String get _timeLabel =>
      '${_time.hour.toString().padLeft(2, '0')}:'
      '${_time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Agendar retorno', style: AppTheme.titleStyle(size: 20)),
            Text(
              'Marina Souza',
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: _ModeChip(
                  label: 'Presencial',
                  icon: Icons.place_outlined,
                  selected: _inPerson,
                  onTap: () => setState(() => _inPerson = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ModeChip(
                  label: 'Remoto',
                  icon: Icons.videocam_outlined,
                  selected: !_inPerson,
                  onTap: () => setState(() => _inPerson = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('Data'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(2026, 1, 1),
                          lastDate: DateTime(2027, 12, 31),
                        );
                        if (picked != null) setState(() => _date = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(),
                        child: Text(_dateLabel),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('Horário'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _time,
                        );
                        if (picked != null) setState(() => _time = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(),
                        child: Text(_timeLabel),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_inPerson) ...[
            const SizedBox(height: 18),
            const SectionLabel('Local (só presencial)'),
            const SizedBox(height: 8),
            PvaiCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UBS Jardim Ouro Branco',
                    style: AppTheme.titleStyle(size: 16),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.map_outlined,
                        color: AppTheme.brand,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Rua Getúlio Vargas, 1200 · Centro · Paranavaí-PR',
                    style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _inPerson
                          ? 'Retorno presencial confirmado (demo).'
                          : 'Retorno remoto confirmado (demo).',
                    ),
                  ),
                );
                context.pop();
              },
              child: Text(
                _inPerson
                    ? 'Confirmar retorno presencial'
                    : 'Confirmar retorno remoto',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.brand : AppTheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppTheme.brand : AppTheme.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : AppTheme.ink),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
