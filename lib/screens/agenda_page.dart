import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firebase_service.dart';
import 'agenda_dia_page.dart';
import 'novo_agendamento_page.dart';

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  Map<DateTime, List<Map<String, dynamic>>> _agendamentos = {};
  Map<DateTime, Map<String, dynamic>> _configAgenda = {};
  Map<DateTime, List<Map<String, dynamic>>> _aniversariantes = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarTodosDados();
  }

  Future<void> _carregarTodosDados() async {
    print('🔄 ========== RECARREGANDO AGENDA ==========');
    setState(() => _isLoading = true);
    
    await _carregarAgendamentos();
    await _carregarConfigAgenda();
    await _carregarAniversariantes();
    
    print('✅ ========== DADOS RECARREGADOS ==========');
    setState(() => _isLoading = false);
  }

  Future<void> _carregarAgendamentos() async {
    final agendamentos = await FirebaseService.carregarAgendamentosMes(
      _focusedDay.year,
      _focusedDay.month,
    );
    setState(() {
      _agendamentos = agendamentos;
    });
  }

  Future<void> _carregarConfigAgenda() async {
    try {
      final config = await FirebaseService.carregarConfigAgendaMes(
        _focusedDay.year,
        _focusedDay.month,
      );
      
      final Map<DateTime, Map<String, dynamic>> configPorDia = {};
      
      config.forEach((diaStr, dados) {
        final dia = int.tryParse(diaStr);
        if (dia != null) {
          final data = DateTime(_focusedDay.year, _focusedDay.month, dia);
          configPorDia[data] = Map<String, dynamic>.from(dados);
        }
      });
      
      setState(() {
        _configAgenda = configPorDia;
      });
    } catch (e) {
      print('Erro ao carregar config agenda: $e');
    }
  }

  Future<void> _carregarAniversariantes() async {
    try {
      final clientes = await FirebaseService.carregarClientes();
      final Map<DateTime, List<Map<String, dynamic>>> aniversariantesPorDia = {};
      
      for (var cliente in clientes) {
        if (cliente.aniversario != null && cliente.aniversario!.isNotEmpty) {
          final aniversario = cliente.aniversario!;
          final partes = aniversario.split('-');
          if (partes.length == 3) {
            final dia = int.parse(partes[2]);
            final mes = int.parse(partes[1]);
            
            if (mes == _focusedDay.month) {
              final data = DateTime(_focusedDay.year, mes, dia);
              if (!aniversariantesPorDia.containsKey(data)) {
                aniversariantesPorDia[data] = [];
              }
              aniversariantesPorDia[data]!.add({
                'id': cliente.uid,
                'nome': cliente.nome,
              });
            }
          }
        }
      }
      
      setState(() {
        _aniversariantes = aniversariantesPorDia;
      });
    } catch (e) {
      print('Erro ao carregar aniversariantes: $e');
    }
  }

  void _mesAnterior() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1, 1);
    });
    _carregarTodosDados();
  }

  void _proximoMes() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 1);
    });
    _carregarTodosDados();
  }

  // ✅ CORRIGIDO: sempre recarrega ao voltar, independente do result
  void _abrirDia(DateTime data) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgendaDiaPage(data: data),
      ),
    );
    // Recarrega sempre que voltar da tela do dia
    _carregarTodosDados();
  }

  String _getStatusDia(DateTime data) {
    final config = _configAgenda[data];
    final temHorarios = config != null && config['ativo'] == true && 
                        config['horarios'] != null && (config['horarios'] as List).isNotEmpty;
    
    if (!temHorarios) return 'fechado';
    
    final totalHorarios = (config['horarios'] as List).length;
    final horariosConfig = List<String>.from(config['horarios']);
    final agendamentos = _agendamentos[data] ?? [];

    // ✅ CORRIGIDO: contar slots realmente ocupados via horarios_bloqueados
    final Set<String> horariosBloqueados = {};
    for (var ag in agendamentos) {
      if (ag['horarios_bloqueados'] is List) {
        for (var h in ag['horarios_bloqueados']) {
          horariosBloqueados.add(h.toString());
        }
      }
    }
    int slotsOcupados = horariosConfig.where((h) => horariosBloqueados.contains(h)).length;

    if (slotsOcupados == 0) return 'disponivel';
    if (slotsOcupados >= totalHorarios) return 'lotado';
    return 'com_agendamentos';
  }

  Color _getCorBorda(DateTime data) {
    final status = _getStatusDia(data);
    
    switch (status) {
      case 'disponivel':
        return const Color(0xFF4CAF50);
      case 'com_agendamentos':
        return const Color(0xFFFF9800);
      case 'lotado':
        return const Color(0xFFF44336);
      default:
        return Colors.transparent;
    }
  }

  double _getEspessuraBorda(DateTime data) {
    final status = _getStatusDia(data);
    return status != 'fechado' ? 3.0 : 0.0;
  }

  bool _isHoje(DateTime data) {
    final hoje = DateTime.now();
    return data.year == hoje.year &&
           data.month == hoje.month &&
           data.day == hoje.day;
  }

  bool _isSelecionado(DateTime data) {
    return data.year == _selectedDay.year &&
           data.month == _selectedDay.month &&
           data.day == _selectedDay.day;
  }

  @override
  Widget build(BuildContext context) {
    final monthFormat = DateFormat.yMMMM('pt_BR');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NovoAgendamentoPage(),
                ),
              );
              // ✅ Recarrega sempre ao voltar de novo agendamento
              _carregarTodosDados();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : Column(
              children: [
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
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: const Color(0xFFF4F1EA),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _buildLegenda(const Color(0xFF4CAF50), 'Disponível'),
                      _buildLegenda(const Color(0xFFFF9800), 'Com agendamentos'),
                      _buildLegenda(const Color(0xFFF44336), 'Lotado'),
                      _buildLegendaIcon(Icons.cake, 'Aniversário'),
                    ],
                  ),
                ),
                
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: const Color(0xFFF4F1EA),
                  child: Row(
                    children: ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'].map((dia) => 
                      Expanded(
                        child: Center(
                          child: Text(
                            dia,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                        ),
                      ),
                    ).toList(),
                  ),
                ),
                
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: _diasNoMes(),
                    itemBuilder: (context, index) {
                      final dia = _getDia(index);
                      if (dia == 0) return const SizedBox();
                      
                      final data = DateTime(_focusedDay.year, _focusedDay.month, dia);
                      final status = _getStatusDia(data);
                      final corBorda = _getCorBorda(data);
                      final espessuraBorda = _getEspessuraBorda(data);
                      final temAniversario = _aniversariantes.containsKey(data);
                      final isHoje = _isHoje(data);
                      final isSelecionado = _isSelecionado(data);
                      final numAgendamentos = _agendamentos[data]?.length ?? 0;
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedDay = data);
                          _abrirDia(data);
                        },
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: isHoje
                                ? const Color(0xFFFFF9C4).withOpacity(0.3)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: corBorda,
                              width: espessuraBorda,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      dia.toString(),
                                      style: TextStyle(
                                        color: status == 'fechado' && !isHoje
                                            ? const Color(0xFFA48D78).withOpacity(0.5)
                                            : const Color(0xFFA48D78),
                                        fontWeight: isSelecionado ? FontWeight.bold : FontWeight.normal,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (numAgendamentos > 0)
                                      Text(
                                        '$numAgendamentos',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: const Color(0xFFA48D78).withOpacity(0.7),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (temAniversario)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Icon(
                                    Icons.cake,
                                    size: 12,
                                    color: const Color(0xFFA48D78).withOpacity(0.6),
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

  Widget _buildLegenda(Color cor, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            border: Border.all(color: cor, width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          texto,
          style: const TextStyle(fontSize: 12, color: Color(0xFFA48D78)),
        ),
      ],
    );
  }

  Widget _buildLegendaIcon(IconData icone, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: const Color(0xFFA48D78)),
        const SizedBox(width: 4),
        Text(
          texto,
          style: const TextStyle(fontSize: 12, color: Color(0xFFA48D78)),
        ),
      ],
    );
  }

  int _diasNoMes() {
    final primeiroDia = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final ultimoDia = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);
    final diaSemanaInicio = primeiroDia.weekday % 7;
    return diaSemanaInicio + ultimoDia.day;
  }

  int _getDia(int index) {
    final primeiroDia = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final diaSemanaInicio = primeiroDia.weekday % 7;
    
    if (index < diaSemanaInicio) return 0;
    
    final dia = index - diaSemanaInicio + 1;
    final ultimoDia = DateTime(_focusedDay.year, _focusedDay.month + 1, 0).day;
    
    return dia <= ultimoDia ? dia : 0;
  }
}