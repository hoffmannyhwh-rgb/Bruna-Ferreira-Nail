import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/servico_model.dart';

class ServicoFormPage extends StatefulWidget {
  final ServicoModel? servico;
  final VoidCallback onSaved;

  const ServicoFormPage({
    super.key,
    this.servico,
    required this.onSaved,
  });

  @override
  State<ServicoFormPage> createState() => _ServicoFormPageState();
}

class _ServicoFormPageState extends State<ServicoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _precoController = TextEditingController();
  final _tempoController = TextEditingController();
  bool _isLoading = false;
  bool _ativo = true;

  @override
  void initState() {
    super.initState();
    if (widget.servico != null) {
      _nomeController.text = widget.servico!.nome;
      _descricaoController.text = widget.servico!.descricao ?? '';
      _precoController.text = widget.servico!.preco.toStringAsFixed(2);
      _tempoController.text = widget.servico!.tempo.toString();
      _ativo = widget.servico!.ativo;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _precoController.dispose();
    _tempoController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final servico = ServicoModel(
      id: widget.servico?.id ?? '',
      nome: _nomeController.text,
      descricao: _descricaoController.text.isEmpty ? null : _descricaoController.text,
      preco: double.parse(_precoController.text.replaceAll(',', '.')),
      tempo: int.parse(_tempoController.text),
      ativo: _ativo,
    );

    final sucesso = await FirebaseService.salvarServico(servico);

    if (sucesso && mounted) {
      widget.onSaved();
      Navigator.pop(context);
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao salvar serviço'),
          backgroundColor: Color(0xFFA48D78),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdicao = widget.servico != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdicao ? 'Editar Serviço' : 'Novo Serviço'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do serviço *',
                  labelStyle: TextStyle(color: Color(0xFFA48D78)),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Campo obrigatório';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descrição (opcional)',
                  labelStyle: TextStyle(color: Color(0xFFA48D78)),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _precoController,
                      decoration: const InputDecoration(
                        labelText: 'Preço (R\$) *', // ← CORRIGIDO: $ escapado
                        labelStyle: TextStyle(color: Color(0xFFA48D78)),
                        border: OutlineInputBorder(),
                        prefixText: 'R\$ ',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo obrigatório';
                        }
                        if (double.tryParse(value.replaceAll(',', '.')) == null) {
                          return 'Valor inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _tempoController,
                      decoration: const InputDecoration(
                        labelText: 'Tempo (min) *',
                        labelStyle: TextStyle(color: Color(0xFFA48D78)),
                        border: OutlineInputBorder(),
                        suffixText: 'min',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo obrigatório';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Número inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isEdicao)
                SwitchListTile(
                  title: const Text(
                    'Serviço ativo',
                    style: TextStyle(color: Color(0xFFA48D78)),
                  ),
                  value: _ativo,
                  activeColor: const Color(0xFFCBB9A4),
                  onChanged: (value) {
                    setState(() => _ativo = value);
                  },
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _salvar,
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
                      : Text(isEdicao ? 'Atualizar' : 'Cadastrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}