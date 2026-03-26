import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/servico_model.dart';
import 'servico_form.dart'; // ← IMPORTAÇÃO ADICIONADA

class ServicosListaPage extends StatefulWidget {
  const ServicosListaPage({super.key});

  @override
  State<ServicosListaPage> createState() => _ServicosListaPageState();
}

class _ServicosListaPageState extends State<ServicosListaPage> {
  List<ServicoModel> _servicos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarServicos();
  }

  Future<void> _carregarServicos() async {
    setState(() => _isLoading = true);
    final servicos = await FirebaseService.carregarServicos();
    setState(() {
      _servicos = servicos;
      _isLoading = false;
    });
  }

  String _formatarPreco(double preco) {
    return 'R\$ ${preco.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Serviços'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ServicoFormPage(
                    onSaved: _carregarServicos,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : _servicos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.build_circle_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Nenhum serviço cadastrado',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ServicoFormPage(
                                onSaved: _carregarServicos,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCBB9A4),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Adicionar serviço'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _servicos.length,
                  itemBuilder: (context, index) {
                    final servico = _servicos[index];
                    return Card(
                      color: servico.ativo ? const Color(0xFFE6DAC8) : Colors.grey[300],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          servico.nome,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: servico.ativo ? const Color(0xFFA48D78) : Colors.grey[600],
                          ),
                        ),
                        subtitle: servico.descricao != null
                            ? Text(
                                servico.descricao!,
                                style: TextStyle(
                                  color: servico.ativo ? const Color(0xFFA48D78) : Colors.grey[600],
                                ),
                              )
                            : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatarPreco(servico.preco),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: servico.ativo ? const Color(0xFFA48D78) : Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  '⏱️ ${servico.tempo} min',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: servico.ativo ? const Color(0xFFA48D78) : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Color(0xFFA48D78)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ServicoFormPage(
                                      servico: servico,
                                      onSaved: _carregarServicos,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}