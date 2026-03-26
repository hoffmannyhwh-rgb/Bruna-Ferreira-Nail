import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class ConfigAgendaMesPage extends StatefulWidget {
  final int ano;

  const ConfigAgendaMesPage({super.key, required this.ano});

  @override
  State<ConfigAgendaMesPage> createState() => _ConfigAgendaMesPageState();
}

class _ConfigAgendaMesPageState extends State<ConfigAgendaMesPage> {
  late DateTime _focusedDay;
  Map<String, dynamic> _configMes = {};
  bool _isLoading = true;

  final List<String> _horariosPadrao = [
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '12:00', '12:30', '13:00', '13:30',
    '14:00', '14:30', '15:00', '15:30', '16:00', '16:30',
    '17:00', '17:30', '18:00', '18:30', '19:00', '19:30',
    '20:00', '20:30', '21:00', '21:30', '22:00'
  ];

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime(widget.ano, DateTime.now().month, 1);
    _carregarConfigMes();
  }

  String _getMesKey() {
    return '${_focusedDay.year}-${_focusedDay.month.toString().padLeft(2, '0')}';
  }

  Future<void> _carregarConfigMes() async {
    setState(() => _isLoading = true);
    final mesKey = _getMesKey();
    
    try {
      final snapshot = await FirebaseDatabase.instance
          .ref('config_agenda/${widget.ano}/$mesKey')
          .get();
      
      if (snapshot.exists) {
        _configMes = Map<String, dynamic>.from(snapshot.value as Map);
      } else {
        _configMes = {};
      }
    } catch (e) {
      print('Erro ao carregar configuração: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _salvarDia(int dia, bool ativo, List<String> horarios) async {
    final diaKey = dia.toString().padLeft(2, '0');
    final mesKey = _getMesKey();
    
    final Map<String, dynamic> dadosDia = {
      'ativo': ativo,
    };
    
    if (ativo) {
      dadosDia['horarios'] = horarios;
    }
    
    await FirebaseDatabase.instance
        .ref('config_agenda/${widget.ano}/$mesKey/$diaKey')
        .set(dadosDia);
    
    setState(() {
      if (ativo) {
        _configMes[diaKey] = dadosDia;
      } else {
        _configMes.remove(diaKey);
      }
    });
  }

  void _abrirConfigDia(int dia) async {
    final diaKey = dia.toString().padLeft(2, '0');
    final configDia = _configMes[diaKey];
    final bool ativo = configDia != null && configDia['ativo'] == true;
    final List<String> horariosSelecionados = ativo && configDia['horarios'] != null
        ? List<String>.from(configDia['horarios'])
        : [];

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _ConfigDiaDialog(
        dia: dia,
        data: DateTime(_focusedDay.year, _focusedDay.month, dia),
        horariosDisponiveis: _horariosPadrao,
        horariosSelecionados: horariosSelecionados,
        ativo: ativo,
      ),
    );

    if (result != null) {
      _salvarDia(
        dia,
        result['ativo'],
        result['horarios'] as List<String>,
      );
    }
  }

  void _mesAnterior() {
    setState(() {
      if (_focusedDay.month == 1) {
        _focusedDay = DateTime(_focusedDay.year - 1, 12, 1);
      } else {
        _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1, 1);
      }
    });
    _carregarConfigMes();
  }

  void _proximoMes() {
    setState(() {
      if (_focusedDay.month == 12) {
        _focusedDay = DateTime(_focusedDay.year + 1, 1, 1);
      } else {
        _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 1);
      }
    });
    _carregarConfigMes();
  }

  @override
  Widget build(BuildContext context) {
    final monthFormat = DateFormat.yMMMM('pt_BR');
    final diasNoMes = DateTime(_focusedDay.year, _focusedDay.month + 1, 0).day;
    final primeiroDiaSemana = DateTime(_focusedDay.year, _focusedDay.month, 1).weekday;
    // Ajustar para segunda como primeiro dia (1=segunda, 7=domingo)
    final diaInicio = primeiroDiaSemana == 7 ? 0 : primeiroDiaSemana;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.ano} - ${monthFormat.format(_focusedDay)}'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : Column(
              children: [
                // Navegação entre meses
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFFE6DAC8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, color: Color(0xFFA48D78)),
                        onPressed: _mesAnterior,
                      ),
                      Text(
                        monthFormat.format(_focusedDay),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFA48D78),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, color: Color(0xFFA48D78)),
                        onPressed: _proximoMes,
                      ),
                    ],
                  ),
                ),
                
                // Dias da semana
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: const Color(0xFFF4F1EA),
                  child: Row(
                    children: ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
                        .map((dia) => Expanded(
                              child: Center(
                                child: Text(
                                  dia,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFA48D78),
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                
                // Calendário
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 1,
                    ),
                    itemCount: 42, // 6 semanas * 7 dias
                    itemBuilder: (context, index) {
                      final dia = index - diaInicio + 1;
                      
                      if (dia < 1 || dia > diasNoMes) {
                        return const SizedBox();
                      }
                      
                      final diaKey = dia.toString().padLeft(2, '0');
                      final config = _configMes[diaKey];
                      final isAtivo = config != null && config['ativo'] == true;
                      final isHoje = _isHoje(dia);
                      
                      return GestureDetector(
                        onTap: () => _abrirConfigDia(dia),
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: isAtivo
                                ? const Color(0xFFCBB9A4)
                                : const Color(0xFFE6DAC8),
                            borderRadius: BorderRadius.circular(8),
                            border: isHoje
                                ? Border.all(color: const Color(0xFFA48D78), width: 2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dia.toString(),
                                style: TextStyle(
                                  color: isAtivo ? Colors.white : const Color(0xFFA48D78),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (isAtivo && config['horarios'] != null)
                                Text(
                                  '${(config['horarios'] as List).length} horários',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white70,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  bool _isHoje(int dia) {
    final hoje = DateTime.now();
    return hoje.year == _focusedDay.year &&
           hoje.month == _focusedDay.month &&
           hoje.day == dia;
  }
}

// Dialog para configurar um dia específico
class _ConfigDiaDialog extends StatefulWidget {
  final int dia;
  final DateTime data;
  final List<String> horariosDisponiveis;
  final List<String> horariosSelecionados;
  final bool ativo;

  const _ConfigDiaDialog({
    required this.dia,
    required this.data,
    required this.horariosDisponiveis,
    required this.horariosSelecionados,
    required this.ativo,
  });

  @override
  State<_ConfigDiaDialog> createState() => _ConfigDiaDialogState();
}

class _ConfigDiaDialogState extends State<_ConfigDiaDialog> {
  late bool _ativo;
  late List<String> _horariosSelecionados;

  @override
  void initState() {
    super.initState();
    _ativo = widget.ativo;
    _horariosSelecionados = List.from(widget.horariosSelecionados);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Configurar ${widget.data.day}/${widget.data.month}/${widget.data.year}',
        style: const TextStyle(color: Color(0xFFA48D78)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text(
                'Dia disponível',
                style: TextStyle(color: Color(0xFFA48D78)),
              ),
              value: _ativo,
              activeColor: const Color(0xFFCBB9A4),
              onChanged: (value) {
                setState(() {
                  _ativo = value;
                  if (!_ativo) {
                    _horariosSelecionados.clear();
                  }
                });
              },
            ),
            if (_ativo) ...[
              const SizedBox(height: 16),
              const Text(
                'Horários disponíveis:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFA48D78),
                ),
              ),
              const SizedBox(height: 8),
              ...widget.horariosDisponiveis.map((horario) {
                return CheckboxListTile(
                  title: Text(horario, style: const TextStyle(color: Color(0xFFA48D78))),
                  value: _horariosSelecionados.contains(horario),
                  activeColor: const Color(0xFFCBB9A4),
                  onChanged: (selected) {
                    setState(() {
                      if (selected == true) {
                        _horariosSelecionados.add(horario);
                      } else {
                        _horariosSelecionados.remove(horario);
                      }
                    });
                  },
                );
              }).toList(),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'ativo': _ativo,
              'horarios': _horariosSelecionados,
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFCBB9A4),
            foregroundColor: Colors.white,
          ),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}