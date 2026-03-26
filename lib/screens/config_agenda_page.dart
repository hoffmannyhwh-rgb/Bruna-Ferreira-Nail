import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ConfigAgendaPage extends StatefulWidget {
  const ConfigAgendaPage({super.key});

  @override
  State<ConfigAgendaPage> createState() => _ConfigAgendaPageState();
}

class _ConfigAgendaPageState extends State<ConfigAgendaPage> {
  final Map<String, Map<String, dynamic>> _dias = {
    'segunda': {'nome': 'Segunda', 'ativo': true, 'inicio': '09:00', 'fim': '18:00'},
    'terca': {'nome': 'Terça', 'ativo': true, 'inicio': '09:00', 'fim': '18:00'},
    'quarta': {'nome': 'Quarta', 'ativo': true, 'inicio': '09:00', 'fim': '18:00'},
    'quinta': {'nome': 'Quinta', 'ativo': true, 'inicio': '09:00', 'fim': '18:00'},
    'sexta': {'nome': 'Sexta', 'ativo': true, 'inicio': '09:00', 'fim': '18:00'},
    'sabado': {'nome': 'Sábado', 'ativo': false, 'inicio': '09:00', 'fim': '13:00'},
    'domingo': {'nome': 'Domingo', 'ativo': false, 'inicio': '09:00', 'fim': '13:00'},
  };

  final List<String> _horarios = [
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '12:00', '12:30', '13:00', '13:30',
    '14:00', '14:30', '15:00', '15:30', '16:00', '16:30',
    '17:00', '17:30', '18:00', '18:30', '19:00', '19:30',
    '20:00', '20:30', '21:00', '21:30', '22:00'
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _carregarConfig();
  }

  Future<void> _carregarConfig() async {
    try {
      final snapshot = await FirebaseDatabase.instance.ref('config_agenda').get();
      if (snapshot.exists) {
        final config = Map<String, dynamic>.from(snapshot.value as Map);
        if (config['dias_trabalho'] != null) {
          final diasSalvos = Map<String, dynamic>.from(config['dias_trabalho']);
          diasSalvos.forEach((key, value) {
            if (_dias.containsKey(key) && value is Map) {
              _dias[key]!['ativo'] = value['ativo'] ?? _dias[key]!['ativo'];
              _dias[key]!['inicio'] = value['inicio'] ?? _dias[key]!['inicio'];
              _dias[key]!['fim'] = value['fim'] ?? _dias[key]!['fim'];
            }
          });
        }
      }
    } catch (e) {
      print('Erro ao carregar configurações: $e');
    }
  }

  Future<void> _salvarConfig() async {
    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> diasParaSalvar = {};
      _dias.forEach((key, value) {
        diasParaSalvar[key] = {
          'ativo': value['ativo'],
          'inicio': value['inicio'],
          'fim': value['fim'],
        };
      });

      await FirebaseDatabase.instance.ref('config_agenda').set({
        'dias_trabalho': diasParaSalvar,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configurações salvas com sucesso!'),
            backgroundColor: Color(0xFFCBB9A4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: const Color(0xFFA48D78),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar Agenda'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _salvarConfig,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Dias de trabalho',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA48D78),
                  ),
                ),
                const SizedBox(height: 16),
                ..._dias.keys.map((key) {
                  final dia = _dias[key]!;
                  return Card(
                    color: const Color(0xFFE6DAC8),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: Text(
                              dia['nome'],
                              style: const TextStyle(color: Color(0xFFA48D78)),
                            ),
                            value: dia['ativo'],
                            activeColor: const Color(0xFFCBB9A4),
                            onChanged: (value) {
                              setState(() {
                                dia['ativo'] = value;
                              });
                            },
                          ),
                          if (dia['ativo'])
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: dia['inicio'],
                                    items: _horarios.map((h) {
                                      return DropdownMenuItem(
                                        value: h,
                                        child: Text(h),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        dia['inicio'] = value!;
                                      });
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Início',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: dia['fim'],
                                    items: _horarios.map((h) {
                                      return DropdownMenuItem(
                                        value: h,
                                        child: Text(h),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        dia['fim'] = value!;
                                      });
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Fim',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
    );
  }
}