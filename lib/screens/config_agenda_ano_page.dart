import 'package:flutter/material.dart';
import 'config_agenda_mes_page.dart';

class ConfigAgendaAnoPage extends StatefulWidget {
  const ConfigAgendaAnoPage({super.key});

  @override
  State<ConfigAgendaAnoPage> createState() => _ConfigAgendaAnoPageState();
}

class _ConfigAgendaAnoPageState extends State<ConfigAgendaAnoPage> {
  final int _anoAtual = DateTime.now().year;
  late List<int> _anos;

  @override
  void initState() {
    super.initState();
    // Gerar anos: do atual até atual + 10
    _anos = List.generate(11, (index) => _anoAtual + index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecionar Ano'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _anos.length,
        itemBuilder: (context, index) {
          final ano = _anos[index];
          final isAtual = ano == _anoAtual;

          return Card(
            color: const Color(0xFFE6DAC8),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(
                ano.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: isAtual ? FontWeight.bold : FontWeight.normal,
                  color: const Color(0xFFA48D78),
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFFA48D78)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ConfigAgendaMesPage(ano: ano),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}