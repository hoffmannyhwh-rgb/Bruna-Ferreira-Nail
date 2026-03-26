import 'package:flutter/material.dart';
import '../services/google_calendar_service.dart';

class GoogleCalendarConfigPage extends StatefulWidget {
  const GoogleCalendarConfigPage({super.key});

  @override
  State<GoogleCalendarConfigPage> createState() => _GoogleCalendarConfigPageState();
}

class _GoogleCalendarConfigPageState extends State<GoogleCalendarConfigPage> {
  bool _isConnected = false;
  String? _email;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarStatus();
  }

  Future<void> _carregarStatus() async {
    setState(() => _isLoading = true);
    _isConnected = await GoogleCalendarService.isConnected();
    if (_isConnected) {
      _email = await GoogleCalendarService.getConnectedEmail();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _conectar() async {
    setState(() => _isLoading = true);
    final success = await GoogleCalendarService.signIn();
    if (success && mounted) {
      _carregarStatus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Google Calendar conectado com sucesso!'),
          backgroundColor: Color(0xFFCBB9A4),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Erro ao conectar com Google Calendar'),
          backgroundColor: Color(0xFFA48D78),
        ),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _desconectar() async {
    setState(() => _isLoading = true);
    await GoogleCalendarService.signOut();
    _carregarStatus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🔓 Conta desconectada do Google Calendar'),
        backgroundColor: Color(0xFFCBB9A4),
      ),
    );
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Calendar'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6DAC8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.calendar_month,
                      size: 40,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '🗓️ Google Calendar',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_isConnected) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6DAC8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 48,
                            color: Color(0xFF4CAF50),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '✅ Conectado',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _email ?? 'Conta conectada',
                            style: const TextStyle(
                              color: Color(0xFFA48D78),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Os agendamentos serão sincronizados automaticamente com sua agenda Google.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _desconectar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA48D78),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Desconectar conta'),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6DAC8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.sync_disabled,
                            size: 48,
                            color: Color(0xFFA48D78),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '⚠️ Não conectado',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Conecte sua conta Google para sincronizar os agendamentos automaticamente.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _conectar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCBB9A4),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Entrar com Google'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Os agendamentos criados no app serão automaticamente adicionados ao seu Google Calendar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}