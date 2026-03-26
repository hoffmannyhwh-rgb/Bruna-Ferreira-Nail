import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../services/google_calendar_service.dart'; // ⭐ NOVA IMPORTAÇÃO
import 'novo_agendamento_page.dart';

class AgendaDiaPage extends StatefulWidget {
  final DateTime data;

  const AgendaDiaPage({super.key, required this.data});

  @override
  State<AgendaDiaPage> createState() => _AgendaDiaPageState();
}

class _AgendaDiaPageState extends State<AgendaDiaPage> {
  List<Map<String, dynamic>> _agendamentos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarAgendamentos();
  }

  Future<void> _carregarAgendamentos() async {
    setState(() => _isLoading = true);
    final agendamentos = await FirebaseService.carregarAgendamentosDia(widget.data);
    setState(() {
      _agendamentos = agendamentos;
      _isLoading = false;
    });
  }

  String _formatarData() {
    return '${widget.data.day}/${widget.data.month}/${widget.data.year}';
  }

  Future<void> _excluirAgendamento(Map<String, dynamic> agendamento) async {
    final confirmou = await _confirmarAcao(
      'Excluir agendamento',
      'Tem certeza que deseja excluir este agendamento?',
    );
    
    if (!confirmou) return;
    
    setState(() => _isLoading = true);
    
    final sucesso = await FirebaseService.excluirAgendamento(
      data: widget.data,
      horario: agendamento['horario'],
    );
    
    if (sucesso && mounted) {
      // ⭐ SINCRONIZAR COM GOOGLE CALENDAR ⭐
      final googleConnected = await GoogleCalendarService.isConnected();
      if (googleConnected) {
        await GoogleCalendarService.excluirEventoPorCliente(
          clienteNome: agendamento['cliente_nome'],
          data: '${widget.data.day}-${widget.data.month}-${widget.data.year}',
          horario: agendamento['horario'],
        );
      }
      _carregarAgendamentos();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Agendamento excluído com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Erro ao excluir'), backgroundColor: Colors.red),
      );
    }
    
    setState(() => _isLoading = false);
  }

  Future<bool> _confirmarAcao(String titulo, String mensagem) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensagem),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agenda - ${_formatarData()}'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NovoAgendamentoPage(data: widget.data),
                ),
              );
              if (result == true) {
                _carregarAgendamentos();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : _agendamentos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Nenhum agendamento para este dia', style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NovoAgendamentoPage(data: widget.data),
                            ),
                          );
                          if (result == true) {
                            _carregarAgendamentos();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCBB9A4),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Novo agendamento'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _agendamentos.length,
                  itemBuilder: (context, index) {
                    final ag = _agendamentos[index];
                    return Card(
                      color: const Color(0xFFE6DAC8),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: Key(ag['horario']),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _excluirAgendamento(ag),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: ListTile(
                          title: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCBB9A4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  ag['horario'],
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ag['cliente_nome'] ?? 'Cliente',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFA48D78)),
                                    ),
                                    if (ag['servicos'] != null)
                                      Text(
                                        (ag['servicos'] as List).map((s) => s['nome']).join(', '),
                                        style: const TextStyle(fontSize: 12, color: Color(0xFFA48D78)),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Color(0xFFA48D78)),
                                onPressed: () => _excluirAgendamento(ag),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '⏱️ ${ag['tempo_total']} min • R\$ ${ag['valor_total']},00',
                              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFA48D78)),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}