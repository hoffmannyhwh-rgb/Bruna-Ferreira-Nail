import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class FeedbacksListaPage extends StatefulWidget {
  const FeedbacksListaPage({super.key});

  @override
  State<FeedbacksListaPage> createState() => _FeedbacksListaPageState();
}

class _FeedbacksListaPageState extends State<FeedbacksListaPage> {
  List<Map<String, dynamic>> _feedbacks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarFeedbacks();
  }

  Future<void> _carregarFeedbacks() async {
    setState(() => _isLoading = true);
    final feedbacks = await FirebaseService.carregarFeedbacks();
    setState(() {
      _feedbacks = feedbacks;
      _isLoading = false;
    });
  }

  String _formatarData(String? dataStr) {
    if (dataStr == null) return '';
    try {
      final data = DateTime.parse(dataStr);
      return '${data.day}/${data.month}/${data.year}';
    } catch (e) {
      return dataStr;
    }
  }

  Widget _buildEstrelas(int nota) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < nota ? Icons.star : Icons.star_border,
          color: const Color(0xFFCBB9A4),
          size: 16,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedbacks'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : _feedbacks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.star_border,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Nenhum feedback recebido',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _feedbacks.length,
                  itemBuilder: (context, index) {
                    final fb = _feedbacks[index];
                    return Card(
                      color: const Color(0xFFE6DAC8),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFCBB9A4),
                          child: Text(
                            fb['cliente_nome']?[0]?.toUpperCase() ?? '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          fb['cliente_nome'] ?? 'Cliente',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFA48D78),
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '📅 ${fb['agendamento_data']} às ${fb['agendamento_horario']}',
                              style: const TextStyle(color: Color(0xFFA48D78)),
                            ),
                            const SizedBox(height: 4),
                            _buildEstrelas(fb['nota'] ?? 0),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}