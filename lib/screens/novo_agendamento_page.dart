import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/firebase_service.dart';
import '../services/google_calendar_service.dart'; // ⭐ NOVA IMPORTAÇÃO
import '../models/cliente_model.dart';
import '../models/servico_model.dart';

class NovoAgendamentoPage extends StatefulWidget {
  final DateTime? data;

  const NovoAgendamentoPage({super.key, this.data});

  @override
  State<NovoAgendamentoPage> createState() => _NovoAgendamentoPageState();
}

class _NovoAgendamentoPageState extends State<NovoAgendamentoPage> {
  DateTime _dataSelecionada = DateTime.now();
  String _horarioSelecionado = '';
  ClienteModel? _clienteSelecionado;
  List<ServicoModel> _servicosDisponiveis = [];
  List<ServicoModel> _servicosSelecionados = [];
  List<ClienteModel> _clientes = [];
  List<String> _horariosDisponiveis = [];
  bool _isLoading = true;
  bool _isLoadingServicos = true;
  bool _carregandoHorarios = false;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      _dataSelecionada = widget.data!;
    }
    _carregarDados();
    _carregarHorariosParaData(_dataSelecionada);
  }

  Future<void> _carregarDados() async {
    final clientes = await FirebaseService.carregarClientes();
    final servicos = await FirebaseService.carregarServicos();
    final servicosAtivos = servicos.where((s) => s.ativo).toList();

    setState(() {
      _clientes = clientes;
      _servicosDisponiveis = servicosAtivos;
      _isLoading = false;
      _isLoadingServicos = false;
    });
  }

  Future<void> _carregarHorariosParaData(DateTime data) async {
    setState(() => _carregandoHorarios = true);
    print('📱 Carregando horários para: ${data.day}/${data.month}/${data.year}');
    
    final horarios = await FirebaseService.gerarHorariosDisponiveis(data);
    
    print('📱 Horários recebidos: $horarios');
    
    setState(() {
      _horariosDisponiveis = horarios;
      if (horarios.isNotEmpty) {
        _horarioSelecionado = horarios.first;
      }
      _carregandoHorarios = false;
    });
  }

  int _calcularTempoTotal() {
    return _servicosSelecionados.fold(0, (sum, s) => sum + s.tempo);
  }

  double _calcularValorTotal() {
    return _servicosSelecionados.fold(0.0, (sum, s) => sum + s.preco);
  }

  Future<void> _salvarAgendamento() async {
    final user = FirebaseAuth.instance.currentUser;
    print('🔐 Usuário logado: ${user?.email}');
    print('🔐 UID: ${user?.uid}');
    
    if (user == null) {
      _mostrarSnackBar('Você precisa estar logado para agendar');
      return;
    }

    if (_clienteSelecionado == null) {
      _mostrarSnackBar('Selecione um cliente');
      return;
    }

    if (_servicosSelecionados.isEmpty) {
      _mostrarSnackBar('Selecione pelo menos um serviço');
      return;
    }

    if (_horarioSelecionado.isEmpty) {
      _mostrarSnackBar('Selecione um horário');
      return;
    }

    setState(() => _isLoading = true);

    final sucesso = await FirebaseService.criarAgendamento(
      data: _dataSelecionada,
      horario: _horarioSelecionado,
      clienteId: _clienteSelecionado!.uid,
      clienteNome: _clienteSelecionado!.nome,
      clienteEmail: _clienteSelecionado!.email,
      clienteTelefone: _clienteSelecionado!.telefone,
      servicos: _servicosSelecionados.map((s) => s.toMap()).toList(),
      tempoTotal: _calcularTempoTotal(),
      valorTotal: _calcularValorTotal().toInt(),
    );

    setState(() => _isLoading = false);

    if (sucesso && mounted) {
      // ⭐ SINCRONIZAR COM GOOGLE CALENDAR ⭐
      final googleConnected = await GoogleCalendarService.isConnected();
      if (googleConnected) {
        await GoogleCalendarService.criarEvento(
          clienteNome: _clienteSelecionado!.nome,
          clienteTelefone: _clienteSelecionado!.telefone,
          data: '${_dataSelecionada.day}-${_dataSelecionada.month}-${_dataSelecionada.year}',
          horario: _horarioSelecionado,
          servicos: _servicosSelecionados.map((s) => s.toMap()).toList(),
          tempoTotal: _calcularTempoTotal(),
          valorTotal: _calcularValorTotal().toInt(),
        );
      }
      Navigator.pop(context, true);
    } else {
      _mostrarSnackBar('Erro ao salvar agendamento');
    }
  }

  void _mostrarSnackBar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: const Color(0xFFA48D78),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Agendamento'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '👤 Cliente',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    color: const Color(0xFFE6DAC8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: _clientes.isEmpty
                          ? const Text(
                              'Nenhum cliente cadastrado',
                              style: TextStyle(color: Color(0xFFA48D78)),
                            )
                          : Container(
                              constraints: const BoxConstraints(minHeight: 56),
                              child: DropdownButton<ClienteModel>(
                                value: _clienteSelecionado,
                                hint: const Text(
                                  'Selecione um cliente',
                                  style: TextStyle(color: Color(0xFFA48D78)),
                                ),
                                isExpanded: true,
                                underline: Container(),
                                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFA48D78)),
                                iconSize: 24,
                                items: _clientes.map((cliente) {
                                  return DropdownMenuItem(
                                    value: cliente,
                                    child: Text(
                                      '${cliente.nome} (${cliente.telefone})',
                                      style: const TextStyle(color: Color(0xFFA48D78)),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (cliente) {
                                  setState(() {
                                    _clienteSelecionado = cliente;
                                  });
                                },
                              ),
                            ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  const Text(
                    '📅 Data e horário',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    color: const Color(0xFFE6DAC8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.calendar_today, color: Color(0xFFA48D78)),
                            title: Text(
                              '${_dataSelecionada.day}/${_dataSelecionada.month}/${_dataSelecionada.year}',
                              style: const TextStyle(color: Color(0xFFA48D78)),
                            ),
                            onTap: () async {
                              final hoje = DateTime.now();
                              final dataInicial = _dataSelecionada.isBefore(hoje) ? hoje : _dataSelecionada;
                              
                              final data = await showDatePicker(
                                context: context,
                                initialDate: dataInicial,
                                firstDate: hoje,
                                lastDate: hoje.add(const Duration(days: 365)),
                              );
                              if (data != null) {
                                setState(() => _dataSelecionada = data);
                                _carregarHorariosParaData(data);
                              }
                            },
                          ),
                          const Divider(color: Color(0xFFCBB9A4)),
                          Row(
                            children: [
                              const Icon(Icons.access_time, color: Color(0xFFA48D78)),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _carregandoHorarios
                                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
                                    : _horariosDisponiveis.isEmpty
                                        ? const Text(
                                            'Nenhum horário disponível',
                                            style: TextStyle(color: Color(0xFFA48D78)),
                                          )
                                        : DropdownButton<String>(
                                            value: _horarioSelecionado,
                                            isExpanded: true,
                                            underline: Container(),
                                            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFA48D78)),
                                            iconSize: 24,
                                            items: _horariosDisponiveis.map((h) {
                                              return DropdownMenuItem(
                                                value: h,
                                                child: Text(h, style: const TextStyle(color: Color(0xFFA48D78))),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              setState(() => _horarioSelecionado = value!);
                                            },
                                          ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  const Text(
                    '💅 Serviços',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    color: const Color(0xFFE6DAC8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _isLoadingServicos
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
                          : _servicosDisponiveis.isEmpty
                              ? const Text(
                                  'Nenhum serviço disponível',
                                  style: TextStyle(color: Color(0xFFA48D78)),
                                )
                              : Column(
                                  children: _servicosDisponiveis.map((servico) {
                                    final isSelected = _servicosSelecionados.contains(servico);
                                    return CheckboxListTile(
                                      title: Text(
                                        servico.nome,
                                        style: const TextStyle(color: Color(0xFFA48D78)),
                                      ),
                                      subtitle: Text(
                                        'R\$ ${servico.preco.toStringAsFixed(2).replaceAll('.', ',')} • ${servico.tempo} min',
                                        style: const TextStyle(color: Color(0xFFA48D78)),
                                      ),
                                      value: isSelected,
                                      activeColor: const Color(0xFFCBB9A4),
                                      onChanged: (selected) {
                                        setState(() {
                                          if (selected == true) {
                                            _servicosSelecionados.add(servico);
                                          } else {
                                            _servicosSelecionados.remove(servico);
                                          }
                                        });
                                      },
                                    );
                                  }).toList(),
                                ),
                    ),
                  ),
                  
                  if (_servicosSelecionados.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: const Color(0xFFE6DAC8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Text(
                              '📋 Resumo',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFA48D78),
                              ),
                            ),
                            const Divider(color: Color(0xFFCBB9A4)),
                            ..._servicosSelecionados.map((s) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(s.nome, style: const TextStyle(color: Color(0xFFA48D78))),
                                  Text(
                                    'R\$ ${s.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                                    style: const TextStyle(color: Color(0xFFA48D78)),
                                  ),
                                ],
                              ),
                            )),
                            const Divider(color: Color(0xFFCBB9A4)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFA48D78),
                                  ),
                                ),
                                Text(
                                  '⏱️ ${_calcularTempoTotal()} min • R\$ ${_calcularValorTotal().toStringAsFixed(2).replaceAll('.', ',')}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFA48D78),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _salvarAgendamento,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFCBB9A4),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Salvar agendamento'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}