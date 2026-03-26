import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'screens/clientes_lista.dart';
import 'screens/agenda_page.dart';
import 'screens/agenda_dia_page.dart';
import 'screens/servicos_lista.dart';
import 'screens/feedbacks_lista.dart';
import 'screens/config_agenda_ano_page.dart';
import 'screens/google_calendar_config.dart'; // NOVA IMPORTAÇÃO
import 'services/firebase_service.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('pt_BR', null);
  runApp(const BrunaApp());
}

class BrunaApp extends StatelessWidget {
  const BrunaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bruna Ferreira Nails',
      theme: ThemeData(
        primaryColor: const Color(0xFFCBB9A4),
        scaffoldBackgroundColor: const Color(0xFFF4F1EA),
        fontFamily: 'system-ui',
        colorScheme: const ColorScheme(
          primary: Color(0xFFCBB9A4),
          secondary: Color(0xFFA48D78),
          surface: Color(0xFFE6DAC8),
          background: Color(0xFFF4F1EA),
          error: Color(0xFFA48D78),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFFA48D78),
          onBackground: Color(0xFFA48D78),
          onError: Colors.white,
          brightness: Brightness.light,
        ),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isLoading = false;

  final String _emailBruna = 'yasduu@gmail.com';

  Future<void> _login() async {
    setState(() => _isLoading = true);

    try {
      final user = await AuthService.login(
        _emailController.text.trim(),
        _senhaController.text.trim(),
      );

      if (user != null && AuthService.isBruna(user)) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardPage()),
          );
        }
      } else {
        await AuthService.logout();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⛔ Acesso negado. Este app é apenas para a Bruna.'),
              backgroundColor: Color(0xFFA48D78),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ E-mail ou senha inválidos'),
            backgroundColor: Color(0xFFA48D78),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _recuperarSenha() async {
    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Digite seu e-mail primeiro'),
          backgroundColor: Color(0xFFCBB9A4),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.resetPassword(_emailController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📧 E-mail de recuperação enviado! Verifique sua caixa de entrada.'),
            backgroundColor: Color(0xFFCBB9A4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Erro ao enviar e-mail'),
            backgroundColor: Color(0xFFA48D78),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6DAC8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.brush,
                    size: 50,
                    color: Color(0xFFA48D78),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Bruna Ferreira Nails',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA48D78),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Área da Bruna',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFFCBB9A4),
                  ),
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    hintText: 'E-mail',
                    prefixIcon: const Icon(Icons.email, color: Color(0xFFA48D78)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE6DAC8)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFCBB9A4), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _senhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Senha',
                    prefixIcon: const Icon(Icons.lock, color: Color(0xFFA48D78)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE6DAC8)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFCBB9A4), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _recuperarSenha,
                    child: const Text(
                      'Esqueceu a senha?',
                      style: TextStyle(
                        color: Color(0xFFCBB9A4),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCBB9A4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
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
                        : const Text(
                            'Entrar',
                            style: TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _totalClientes = 0;
  int _agendamentosHoje = 0;
  List<Map<String, dynamic>> _aniversariantes = [];
  
  List<Map<String, dynamic>> _agendamentosHojeLista = [];
  List<Map<String, dynamic>> _proximosDias = [];
  bool _isLoadingAgenda = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
    _carregarAgenda();
  }

  Future<void> _carregarDados() async {
    final total = await FirebaseService.totalClientes();
    final agendamentos = await FirebaseService.agendamentosHoje();
    final aniversariantes = await FirebaseService.aniversariantesHoje();

    setState(() {
      _totalClientes = total;
      _agendamentosHoje = agendamentos;
      _aniversariantes = aniversariantes;
    });
  }

  Future<void> _carregarAgenda() async {
    setState(() => _isLoadingAgenda = true);
    
    final hoje = DateTime.now();
    final hojeNormalizado = DateTime(hoje.year, hoje.month, hoje.day);

    final agendamentosMesAtual = await FirebaseService.carregarAgendamentosMes(hoje.year, hoje.month);
    final proximoMes = DateTime(hoje.year, hoje.month + 1, 1);
    final agendamentosProximoMes = await FirebaseService.carregarAgendamentosMes(proximoMes.year, proximoMes.month);
    final agendamentos = {...agendamentosMesAtual, ...agendamentosProximoMes};

    final configMesAtual = await FirebaseService.carregarConfigAgendaMes(hoje.year, hoje.month);
    final configProximoMes = await FirebaseService.carregarConfigAgendaMes(proximoMes.year, proximoMes.month);

    List<Map<String, dynamic>> agendamentosHoje = [];
    for (var entry in agendamentos.entries) {
      final dataNorm = DateTime(entry.key.year, entry.key.month, entry.key.day);
      if (dataNorm == hojeNormalizado) {
        agendamentosHoje = entry.value;
        break;
      }
    }
    if (agendamentosHoje.isNotEmpty) {
      setState(() {
        _agendamentosHojeLista = agendamentosHoje;
      });
    }

    final List<Map<String, dynamic>> proximos = [];
    for (int i = 1; i <= 7; i++) {
      final data = hojeNormalizado.add(Duration(days: i));
      final dataNorm = DateTime(data.year, data.month, data.day);

      List<Map<String, dynamic>> agendamentosDia = [];
      for (var entry in agendamentos.entries) {
        final dataKey = DateTime(entry.key.year, entry.key.month, entry.key.day);
        if (dataKey == dataNorm) {
          agendamentosDia = entry.value;
          break;
        }
      }

      final config = data.month == hoje.month ? configMesAtual : configProximoMes;
      final diaKey = data.day.toString().padLeft(2, '0');
      final configDia = config[diaKey];

      int totalHorarios = 0;
      if (configDia != null && configDia['ativo'] == true && configDia['horarios'] != null) {
        totalHorarios = (configDia['horarios'] as List).length;
      }

      int slotsOcupados = 0;
      if (configDia != null && configDia['horarios'] != null) {
        final horariosConfig = List<String>.from(configDia['horarios']);
        final Set<String> horariosBloqueados = {};
        for (var ag in agendamentosDia) {
          if (ag['horarios_bloqueados'] is List) {
            for (var h in ag['horarios_bloqueados']) {
              horariosBloqueados.add(h.toString());
            }
          }
        }
        for (var h in horariosConfig) {
          if (horariosBloqueados.contains(h)) slotsOcupados++;
        }
      }

      int agendamentosCount = agendamentosDia.length;

      String status = 'fechado';
      Color cor = Colors.grey[400]!;

      if (totalHorarios > 0) {
        if (slotsOcupados == 0) {
          status = 'disponivel';
          cor = const Color(0xFF4CAF50);
        } else if (slotsOcupados >= totalHorarios) {
          status = 'lotado';
          cor = const Color(0xFFF44336);
        } else {
          status = 'com_agendamentos';
          cor = const Color(0xFFFF9800);
        }
      }

      proximos.add({
        'data': data,
        'dia': data.day,
        'mes': data.month,
        'semana': _getDiaSemana(data.weekday),
        'agendamentos': agendamentosCount,
        'totalHorarios': totalHorarios,
        'status': status,
        'cor': cor,
        'agendamentosLista': agendamentosDia,
      });
    }

    setState(() {
      _proximosDias = proximos;
      _isLoadingAgenda = false;
    });
  }

  String _getDiaSemana(int weekday) {
    const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
    return dias[weekday - 1];
  }

  String _formatarHorario(String horario) {
    return horario.substring(0, 5);
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.getCurrentUser();
    final nome = user?.displayName ?? 'Bruna';
    final hoje = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text('👋 Olá, $nome!'),
        backgroundColor: const Color(0xFFCBB9A4),
        foregroundColor: Colors.white,
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        backgroundColor: const Color(0xFFE6DAC8),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFFCBB9A4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.brush,
                    size: 50,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Color(0xFFA48D78)),
              title: const Text('Dashboard', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Color(0xFFA48D78)),
              title: const Text('Clientes', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ClientesListaPage()),
                );
                _carregarDados();
                _carregarAgenda();
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today, color: Color(0xFFA48D78)),
              title: const Text('Agenda', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AgendaPage()),
                );
                _carregarDados();
                _carregarAgenda();
              },
            ),
            ListTile(
              leading: const Icon(Icons.construction, color: Color(0xFFA48D78)),
              title: const Text('Serviços', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ServicosListaPage()),
                );
                _carregarDados();
                _carregarAgenda();
              },
            ),
            ListTile(
              leading: const Icon(Icons.star, color: Color(0xFFA48D78)),
              title: const Text('Feedbacks', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FeedbacksListaPage()),
                );
                _carregarDados();
                _carregarAgenda();
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month, color: Color(0xFFA48D78)),
              title: const Text('Configurar Agenda', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ConfigAgendaAnoPage()),
                );
                _carregarDados();
                _carregarAgenda();
              },
            ),
            // ⭐ NOVO ITEM - GOOGLE CALENDAR ⭐
            ListTile(
              leading: const Icon(Icons.calendar_month, color: Color(0xFFA48D78)),
              title: const Text('Google Calendar', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GoogleCalendarConfigPage()),
                );
                _carregarDados();
                _carregarAgenda();
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock, color: Color(0xFFA48D78)),
              title: const Text('Alterar senha', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () {
                Navigator.pop(context);
                _mostrarModalAlterarSenha();
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart, color: Color(0xFFA48D78)),
              title: const Text('Relatórios', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navegar para relatórios
              },
            ),
            const Divider(color: Color(0xFFCBB9A4)),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Color(0xFFA48D78)),
              title: const Text('Sair', style: TextStyle(color: Color(0xFFA48D78))),
              onTap: () async {
                await AuthService.logout();
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                }
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📊 Resumo do dia',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFA48D78),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: const Color(0xFFE6DAC8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.today, size: 32, color: Color(0xFFA48D78)),
                          const SizedBox(height: 8),
                          Text(
                            '$_agendamentosHoje',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                          const Text('Agendamentos hoje', style: TextStyle(color: Color(0xFFA48D78))),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: const Color(0xFFE6DAC8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.people, size: 32, color: Color(0xFFA48D78)),
                          const SizedBox(height: 8),
                          Text(
                            '$_totalClientes',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                          const Text('Total de clientes', style: TextStyle(color: Color(0xFFA48D78))),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            if (_aniversariantes.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                color: const Color(0xFFE6DAC8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.cake, color: Color(0xFFA48D78)),
                          SizedBox(width: 8),
                          Text(
                            'Aniversariantes hoje',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA48D78),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._aniversariantes.map((a) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text('🎂 ${a['nome']}', style: const TextStyle(color: Color(0xFFA48D78))),
                      )),
                    ],
                  ),
                ),
              ),
            ],
            
            if (_agendamentosHojeLista.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                '📅 Hoje',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFA48D78),
                ),
              ),
              const SizedBox(height: 8),
              ..._agendamentosHojeLista.map((ag) => Card(
                color: const Color(0xFFE6DAC8),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 60,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBB9A4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _formatarHorario(ag['horario']),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    ag['cliente_nome'] ?? 'Cliente',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                  subtitle: ag['servicos'] != null
                      ? Text(
                          (ag['servicos'] as List).map((s) => s['nome']).join(', '),
                          style: const TextStyle(color: Color(0xFFA48D78)),
                        )
                      : null,
                ),
              )),
            ],
            
            const SizedBox(height: 24),
            const Text(
              '📆 Próximos 7 dias',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFA48D78),
              ),
            ),
            const SizedBox(height: 12),
            if (_isLoadingAgenda)
              const Center(child: CircularProgressIndicator(color: Color(0xFFCBB9A4)))
            else
              Column(
                children: _proximosDias.map((dia) {
                  final List agendamentosDia = dia['agendamentosLista'] ?? [];
                  final String status = dia['status'];
                  final Color cor = dia['cor'];
                  final bool fechado = status == 'fechado';

                  return GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AgendaDiaPage(data: dia['data']),
                        ),
                      );
                      _carregarDados();
                      _carregarAgenda();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6DAC8),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: fechado ? const Color(0xFFCBB9A4).withOpacity(0.3) : cor,
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      dia['semana'],
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: fechado
                                            ? const Color(0xFFA48D78).withOpacity(0.4)
                                            : const Color(0xFFA48D78),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${dia['dia'].toString().padLeft(2, '0')}/${dia['mes'].toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: fechado
                                            ? const Color(0xFFA48D78).withOpacity(0.4)
                                            : const Color(0xFFA48D78),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: cor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: cor.withOpacity(0.4)),
                                  ),
                                  child: Text(
                                    fechado
                                        ? 'Fechado'
                                        : status == 'disponivel'
                                            ? 'Disponível'
                                            : status == 'lotado'
                                                ? 'Lotado'
                                                : '${dia['agendamentos']}/${dia['totalHorarios']} horários',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: fechado ? const Color(0xFFA48D78).withOpacity(0.4) : cor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (fechado) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Sem atendimentos neste dia',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: const Color(0xFFA48D78).withOpacity(0.4),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ] else if (agendamentosDia.isEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Nenhum agendamento ainda',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: const Color(0xFFA48D78).withOpacity(0.6),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 10),
                              ...agendamentosDia.map((ag) {
                                final servicos = ag['servicos'] as List? ?? [];
                                final nomesServicos = servicos
                                    .map((s) => s is Map ? s['nome'] : s.toString())
                                    .join(', ');
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFCBB9A4),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          ag['horario']?.substring(0, 5) ?? '',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ag['cliente_nome'] ?? 'Cliente',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFA48D78),
                                                fontSize: 14,
                                              ),
                                            ),
                                            if (nomesServicos.isNotEmpty)
                                              Text(
                                                nomesServicos,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: const Color(0xFFA48D78).withOpacity(0.75),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarModalAlterarSenha() {
    final senhaAtualController = TextEditingController();
    final novaSenhaController = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Color(0xFFE6DAC8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    '🔐 Alterar senha',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA48D78),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: senhaAtualController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Senha atual',
                    hintStyle: const TextStyle(color: Color(0xFFA48D78)),
                    prefixIcon: const Icon(Icons.lock, color: Color(0xFFA48D78)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBB9A4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBB9A4), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: novaSenhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Nova senha (mínimo 6 caracteres)',
                    hintStyle: const TextStyle(color: Color(0xFFA48D78)),
                    prefixIcon: const Icon(Icons.lock_reset, color: Color(0xFFA48D78)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBB9A4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBB9A4), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () async {
                      if (senhaAtualController.text.isEmpty || novaSenhaController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Preencha todos os campos'),
                            backgroundColor: Color(0xFFCBB9A4),
                          ),
                        );
                        return;
                      }

                      if (novaSenhaController.text.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('A nova senha deve ter no mínimo 6 caracteres'),
                            backgroundColor: Color(0xFFCBB9A4),
                          ),
                        );
                        return;
                      }

                      setModalState(() => isLoading = true);

                      try {
                        await AuthService.changePassword(
                          senhaAtualController.text,
                          novaSenhaController.text,
                        );

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ Senha alterada com sucesso!'),
                              backgroundColor: Color(0xFFCBB9A4),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: const Color(0xFFA48D78),
                            ),
                          );
                        }
                      } finally {
                        setModalState(() => isLoading = false);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCBB9A4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Alterar senha'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}