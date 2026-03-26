import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/cliente_model.dart';

class ClientePerfilPage extends StatefulWidget {
  final String clienteId;
  final ClienteModel dadosCliente;

  const ClientePerfilPage({
    super.key,
    required this.clienteId,
    required this.dadosCliente,
  });

  @override
  State<ClientePerfilPage> createState() => _ClientePerfilPageState();
}

class _ClientePerfilPageState extends State<ClientePerfilPage> {
  List<Map<String, dynamic>> _agendamentos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarAgendamentos();
  }

  Future<void> _carregarAgendamentos() async {
    final agendamentos = await FirebaseService.carregarAgendamentosCliente(widget.clienteId);
    setState(() {
      _agendamentos = agendamentos;
      _isLoading = false;
    });
  }

  String _formatarTelefone(String telefone) {
    if (telefone.length == 11) {
      return '(${telefone.substring(0,2)}) ${telefone.substring(2,7)}-${telefone.substring(7)}';
    } else if (telefone.length == 10) {
      return '(${telefone.substring(0,2)}) ${telefone.substring(2,6)}-${telefone.substring(6)}';
    }
    return telefone;
  }

  String _formatarData(String data) {
    try {
      if (data.contains('-')) {
        final partes = data.split('-');
        return '${partes[2]}/${partes[1]}/${partes[0]}';
      }
      return data;
    } catch (e) {
      return data;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cliente = widget.dadosCliente;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil da Cliente'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com nome e avatar
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFFCBB9A4),
                  child: Text(
                    (cliente.nome.isNotEmpty ? cliente.nome[0] : '?').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cliente.nome,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFA48D78),
                        ),
                      ),
                      if (cliente.telefone.isNotEmpty)
                        Text(
                          _formatarTelefone(cliente.telefone),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFFA48D78),
                          ),
                        ),
                      if (cliente.email.isNotEmpty)
                        Text(
                          cliente.email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFFA48D78),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Divider(color: Color(0xFFCBB9A4)),

            // Seção: Datas especiais
            if (cliente.aniversario != null || cliente.dataComemorativa != null) ...[
              const Text(
                '📅 Datas especiais',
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (cliente.aniversario != null)
                        ListTile(
                          leading: const Icon(Icons.cake, color: Color(0xFFA48D78)),
                          title: Text(
                            'Aniversário: ${_formatarData(cliente.aniversario!)}',
                            style: const TextStyle(color: Color(0xFFA48D78)),
                          ),
                        ),
                      if (cliente.dataComemorativa != null)
                        ListTile(
                          leading: const Icon(Icons.event, color: Color(0xFFA48D78)),
                          title: Text(
                            'Data favorita: ${cliente.dataComemorativa}',
                            style: const TextStyle(color: Color(0xFFA48D78)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Seção: Preferências de unhas
            const Text(
              '💅 Preferências de unhas',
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (cliente.estilo != null)
                      _buildInfoRow('Estilo', cliente.estilo!),
                    if (cliente.formato != null)
                      _buildInfoRow('Formato', cliente.formato!),
                    if (cliente.coresFavoritas != null)
                      _buildInfoRow('Cores favoritas', cliente.coresFavoritas!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Seção: Mimos
            if (cliente.bebida != null || cliente.musica != null) ...[
              const Text(
                '☕ Mimos e preferências',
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (cliente.bebida != null)
                        _buildInfoRow('Bebida', cliente.bebida!),
                      if (cliente.musica != null)
                        _buildInfoRow('Música', cliente.musica!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Seção: Como conheceu
            if (cliente.comoConheceu != null) ...[
              const Text(
                '📊 Origem',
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
                  padding: const EdgeInsets.all(16),
                  child: _buildInfoRow('Conheceu por', cliente.comoConheceu!),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Seção: Autorização
            if (cliente.autorizaFotos != null) ...[
              const Text(
                '📸 Autorização',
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
                  padding: const EdgeInsets.all(16),
                  child: _buildInfoRow(
                    'Fotos para Instagram',
                    cliente.autorizaFotos! ? 'Sim' : 'Não',
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Seção: Histórico de agendamentos
            const Text(
              '📅 Histórico de agendamentos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFA48D78),
              ),
            ),
            const SizedBox(height: 8),

            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
            else if (_agendamentos.isEmpty)
              Card(
                color: const Color(0xFFE6DAC8),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'Nenhum agendamento encontrado',
                      style: TextStyle(color: Color(0xFFA48D78)),
                    ),
                  ),
                ),
              )
            else
              ..._agendamentos.map((ag) => Card(
                color: const Color(0xFFE6DAC8),
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '📅 ${ag['data']} às ${ag['horario']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBB9A4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '✅',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (ag['servicos'] != null)
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: (ag['servicos'] as List).map((s) {
                            final nome = s is Map ? s['nome'] : s.toString();
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F1EA),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFCBB9A4)),
                              ),
                              child: Text(
                                nome,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFA48D78),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        '⏱️ ${ag['tempo_total']} min • R\$ ${ag['valor_total']},00',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA48D78),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFFA48D78),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFFA48D78)),
            ),
          ),
        ],
      ),
    );
  }
}