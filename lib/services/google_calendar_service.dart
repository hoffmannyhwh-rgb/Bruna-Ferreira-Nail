import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart';
import 'package:googleapis_auth/auth.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleCalendarService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [CalendarApi.calendarScope],
  );

  static const String _prefsKey = 'google_calendar_connected';
  static const String _prefsEmailKey = 'google_calendar_email';

  // Verificar se está conectado
  static Future<bool> isConnected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsKey) ?? false;
  }

  // Obter e-mail da conta conectada
  static Future<String?> getConnectedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsEmailKey);
  }

  // Fazer login com Google
  static Future<bool> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, true);
      await prefs.setString(_prefsEmailKey, account.email);

      print('✅ Google Calendar conectado: ${account.email}');
      return true;
    } catch (e) {
      print('❌ Erro ao conectar Google Calendar: $e');
      return false;
    }
  }

  // Fazer logout
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    await prefs.remove(_prefsEmailKey);
    print('🔓 Google Calendar desconectado');
  }

  // Obter cliente autenticado da API
  static Future<CalendarApi?> _getAuthenticatedClient() async {
    if (!await isConnected()) return null;
    
    try {
      final account = await _googleSignIn.signInSilently();
      if (account == null) return null;
      
      final authClient = await account.authenticatedClient();
      return CalendarApi(authClient);
    } catch (e) {
      print('❌ Erro ao autenticar: $e');
      return null;
    }
  }

  // Criar evento no Google Calendar
  static Future<bool> criarEvento({
    required String clienteNome,
    required String clienteTelefone,
    required String data, // formato: "DD-MM-YYYY"
    required String horario,
    required List<Map<String, dynamic>> servicos,
    required int tempoTotal,
    required int valorTotal,
  }) async {
    try {
      final calendar = await _getAuthenticatedClient();
      if (calendar == null) return false;

      // Converter data e horário para DateTime
      final dataParts = data.split('-');
      final horarioParts = horario.split(':');
      
      final dataHoraInicio = DateTime(
        int.parse(dataParts[2]), // ano
        int.parse(dataParts[1]), // mês
        int.parse(dataParts[0]), // dia
        int.parse(horarioParts[0]), // hora
        int.parse(horarioParts[1]), // minuto
      );
      
      final dataHoraFim = dataHoraInicio.add(Duration(minutes: tempoTotal));

      // Lista de serviços
      final servicosLista = servicos.map((s) => s['nome']).join(', ');

      // Criar evento
      final event = Event()
        ..summary = '$clienteNome - Bruna Ferreira Nails'
        ..description = '''
Cliente: $clienteNome
Telefone: $clienteTelefone
Serviços: $servicosLista
Tempo total: ${tempoTotal}min
Valor: R\$ $valorTotal
        '''.trim()
        ..start = EventDateTime()..dateTime = dataHoraInicio
        ..end = EventDateTime()..dateTime = dataHoraFim;

      final result = await calendar.events.insert(
        event,
        'primary',
      );

      print('✅ Evento criado no Google Calendar: ${result.htmlLink}');
      return true;
    } catch (e) {
      print('❌ Erro ao criar evento no Google Calendar: $e');
      return false;
    }
  }

  // Excluir evento do Google Calendar (por título/descrição)
  static Future<bool> excluirEventoPorCliente({
    required String clienteNome,
    required String data,
    required String horario,
  }) async {
    try {
      final calendar = await _getAuthenticatedClient();
      if (calendar == null) return false;

      // Converter data para formato ISO
      final dataParts = data.split('-');
      final dataInicio = DateTime(
        int.parse(dataParts[2]),
        int.parse(dataParts[1]),
        int.parse(dataParts[0]),
      );
      final dataFim = dataInicio.add(const Duration(days: 1));

      // Buscar eventos do dia
      final events = await calendar.events.list(
        'primary',
        timeMin: dataInicio,
        timeMax: dataFim,
        q: clienteNome,
      );

      if (events.items != null) {
        for (var event in events.items!) {
          if (event.summary?.contains(clienteNome) == true) {
            await calendar.events.delete('primary', event.id!);
            print('✅ Evento excluído do Google Calendar: ${event.summary}');
            return true;
          }
        }
      }
      
      return true;
    } catch (e) {
      print('❌ Erro ao excluir evento do Google Calendar: $e');
      return false;
    }
  }

  // Sincronizar todos os agendamentos (opcional)
  static Future<void> sincronizarTodosAgendamentos() async {
    // TODO: Implementar sincronização em massa se necessário
    print('🔄 Sincronizando todos os agendamentos...');
  }
}