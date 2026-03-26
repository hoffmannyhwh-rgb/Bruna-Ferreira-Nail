import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/cliente_model.dart';
import 'cliente_perfil.dart';

class ClientesListaPage extends StatefulWidget {
  const ClientesListaPage({super.key});

  @override
  State<ClientesListaPage> createState() => _ClientesListaPageState();
}

class _ClientesListaPageState extends State<ClientesListaPage> {
  List<ClienteModel> _clientes = [];
  List<ClienteModel> _clientesFiltrados = [];
  final TextEditingController _buscaController = TextEditingController();
  bool _isLoading = true;
  String _ordenacao = 'nome'; // 'nome' ou 'data'

  @override
  void initState() {
    super.initState();
    _carregarClientes();
  }

  Future<void> _carregarClientes() async {
    setState(() => _isLoading = true);

    final clientes = await FirebaseService.carregarClientes();
    
    setState(() {
      _clientes = clientes;
      _ordenarClientes();
      _clientesFiltrados = List.from(_clientes);
      _isLoading = false;
    });
  }

  void _ordenarClientes() {
    if (_ordenacao == 'nome') {
      _clientes.sort((a, b) => a.nome.compareTo(b.nome));
    } else {
      _clientes.sort((a, b) {
        final dataA = a.dataCadastro ?? '';
        final dataB = b.dataCadastro ?? '';
        return dataB.compareTo(dataA);
      });
    }
  }

  void _filtrarClientes(String termo) {
    if (termo.isEmpty) {
      setState(() {
        _clientesFiltrados = List.from(_clientes);
      });
      return;
    }

    final termoLower = termo.toLowerCase();
    setState(() {
      _clientesFiltrados = _clientes.where((cliente) {
        final nome = cliente.nome.toLowerCase();
        final telefone = cliente.telefone;
        final email = cliente.email.toLowerCase();
        
        return nome.contains(termoLower) ||
               telefone.contains(termo) ||
               email.contains(termoLower);
      }).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.white),
            onSelected: (value) {
              setState(() {
                _ordenacao = value;
                _ordenarClientes();
                _filtrarClientes(_buscaController.text);
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'nome',
                child: Text('Ordenar por nome'),
              ),
              const PopupMenuItem(
                value: 'data',
                child: Text('Ordenar por cadastro'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _buscaController,
              decoration: InputDecoration(
                hintText: 'Buscar por nome, telefone ou e-mail',
                hintStyle: const TextStyle(color: Color(0xFFA48D78)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFA48D78)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFCBB9A4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFCBB9A4), width: 2),
                ),
              ),
              onChanged: _filtrarClientes,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
                : _clientesFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _buscaController.text.isEmpty
                                  ? 'Nenhuma cliente cadastrada'
                                  : 'Nenhum resultado encontrado',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _clientesFiltrados.length,
                        itemBuilder: (context, index) {
                          final cliente = _clientesFiltrados[index];
                          return Card(
                            color: const Color(0xFFE6DAC8),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              onTap: () {
                                print('🔵 Clicou no cliente: ${cliente.nome} (${cliente.uid})');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ClientePerfilPage(
                                      clienteId: cliente.uid,
                                      dadosCliente: cliente,
                                    ),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFCBB9A4),
                                child: Text(
                                  cliente.nome.isNotEmpty ? cliente.nome[0].toUpperCase() : '?',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                cliente.nome,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFA48D78),
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (cliente.telefone.isNotEmpty)
                                    Text(
                                      _formatarTelefone(cliente.telefone),
                                      style: const TextStyle(color: Color(0xFFA48D78)),
                                    ),
                                  if (cliente.email.isNotEmpty)
                                    Text(
                                      cliente.email,
                                      style: const TextStyle(color: Color(0xFFA48D78)),
                                    ),
                                ],
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                color: Color(0xFFA48D78),
                                size: 16,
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

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }
}