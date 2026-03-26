import 'package:firebase_database/firebase_database.dart';
import '../models/cliente_model.dart';
import '../models/servico_model.dart';

class FirebaseService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;
  static FirebaseDatabase get database => _database;

  static Future<List<ClienteModel>> carregarClientes() async {
    try {
      final snapshot = await _database.ref('clientes').get();
      if (!snapshot.exists) return [];
      final clientesMap = snapshot.value as Map<dynamic, dynamic>;
      final List<ClienteModel> clientes = [];
      clientesMap.forEach((key, value) {
        if (value is Map) clientes.add(ClienteModel.fromMap(key.toString(), Map<String, dynamic>.from(value)));
      });
      return clientes;
    } catch (e) { print('Erro ao carregar clientes: $e'); return []; }
  }

  static Future<ClienteModel?> carregarCliente(String uid) async {
    try {
      final snapshot = await _database.ref('clientes/$uid').get();
      if (!snapshot.exists) return null;
      return ClienteModel.fromMap(uid, Map<String, dynamic>.from(snapshot.value as Map));
    } catch (e) { print('Erro ao carregar cliente: $e'); return null; }
  }

  static Future<List<Map<String, dynamic>>> carregarAgendamentosCliente(String uid) async {
    try {
      final snapshot = await _database.ref('clientes/$uid/agendamentos').get();
      if (!snapshot.exists) return [];
      final agendamentosMap = snapshot.value as Map<dynamic, dynamic>;
      final List<Map<String, dynamic>> agendamentos = [];
      agendamentosMap.forEach((key, value) {
        if (value is Map) {
          final agendamento = Map<String, dynamic>.from(value);
          agendamento['id'] = key.toString();
          agendamentos.add(agendamento);
        }
      });
      agendamentos.sort((a, b) {
        final dataA = a['data']?.split('/').reversed.join('-') ?? '';
        final dataB = b['data']?.split('/').reversed.join('-') ?? '';
        return dataB.compareTo(dataA);
      });
      return agendamentos;
    } catch (e) { print('Erro ao carregar agendamentos: $e'); return []; }
  }

  static Future<int> totalClientes() async {
    try {
      final snapshot = await _database.ref('clientes').get();
      if (!snapshot.exists) return 0;
      return (snapshot.value as Map<dynamic, dynamic>).length;
    } catch (e) { print('Erro ao contar clientes: $e'); return 0; }
  }

  static Future<int> agendamentosHoje() async {
    try {
      final hoje = DateTime.now();
      final snapshot = await _database.ref('agendamentos/${hoje.day}-${hoje.month}-${hoje.year}').get();
      if (!snapshot.exists) return 0;
      int count = 0;
      (snapshot.value as Map<dynamic, dynamic>).forEach((key, value) {
        if (value is Map && value['status'] == 'confirmado') count++;
      });
      return count;
    } catch (e) { print('Erro ao carregar agendamentos do dia: $e'); return 0; }
  }

  static Future<List<Map<String, dynamic>>> aniversariantesHoje() async {
    try {
      final hoje = DateTime.now();
      final snapshot = await _database.ref('clientes').get();
      if (!snapshot.exists) return [];
      final List<Map<String, dynamic>> aniversariantes = [];
      (snapshot.value as Map<dynamic, dynamic>).forEach((key, value) {
        if (value is Map) {
          final cliente = Map<String, dynamic>.from(value);
          if (cliente['aniversario'] == '${hoje.day}/${hoje.month}') {
            aniversariantes.add({'id': key, 'nome': cliente['nome'] ?? 'Cliente'});
          }
        }
      });
      return aniversariantes;
    } catch (e) { print('Erro ao carregar aniversariantes: $e'); return []; }
  }

  static Future<Map<DateTime, List<Map<String, dynamic>>>> carregarAgendamentosMes(int ano, int mes) async {
    try {
      final Map<DateTime, List<Map<String, dynamic>>> agendamentosPorDia = {};
      final snapshot = await _database.ref('agendamentos').get();
      if (!snapshot.exists) return agendamentosPorDia;
      for (var entry in (snapshot.value as Map<dynamic, dynamic>).entries) {
        final partes = entry.key.toString().split('-');
        if (partes.length == 3) {
          final dia = int.tryParse(partes[0]);
          final mesData = int.tryParse(partes[1]);
          final anoData = int.tryParse(partes[2]);
          if (dia != null && mesData != null && anoData != null && anoData == ano && mesData == mes) {
            final data = DateTime(anoData, mesData, dia);
            if (entry.value is Map) {
              final List<Map<String, dynamic>> agendamentosDia = [];
              (entry.value as Map).forEach((horario, detalhes) {
                if (detalhes is Map && detalhes['status'] == 'confirmado') {
                  final ag = Map<String, dynamic>.from(detalhes);
                  ag['horario'] = horario.toString();
                  agendamentosDia.add(ag);
                }
              });
              agendamentosDia.sort((a, b) => a['horario'].compareTo(b['horario']));
              agendamentosPorDia[data] = agendamentosDia;
            }
          }
        }
      }
      return agendamentosPorDia;
    } catch (e) { print('Erro ao carregar agendamentos do mês: $e'); return {}; }
  }

  static Future<List<Map<String, dynamic>>> carregarAgendamentosDia(DateTime data) async {
    try {
      final dataStr = '${data.day}-${data.month}-${data.year}';
      final snapshot = await _database.ref('agendamentos/$dataStr').get();
      if (!snapshot.exists) return [];
      final List<Map<String, dynamic>> agendamentos = [];
      (snapshot.value as Map<dynamic, dynamic>).forEach((horario, detalhes) {
        if (detalhes is Map && detalhes['status'] == 'confirmado') {
          final ag = Map<String, dynamic>.from(detalhes);
          ag['horario'] = horario.toString();
          agendamentos.add(ag);
        }
      });
      agendamentos.sort((a, b) => a['horario'].compareTo(b['horario']));
      return agendamentos;
    } catch (e) { print('Erro ao carregar agendamentos do dia: $e'); return []; }
  }

  // ==================== CRIAR AGENDAMENTO ====================

  static Future<bool> criarAgendamento({
    required DateTime data,
    required String horario,
    required String clienteId,
    required String clienteNome,
    required String clienteEmail,
    required String clienteTelefone,
    required List<Map<String, dynamic>> servicos,
    required int tempoTotal,
    required int valorTotal,
  }) async {
    try {
      final dataStr = '${data.day}-${data.month}-${data.year}';
      final List<String> horariosBloqueados = [];
      final horarioParts = horario.split(':');
      int horaInicial = int.parse(horarioParts[0]);
      int minutoInicial = int.parse(horarioParts[1]);
      for (int i = 0; i < (tempoTotal / 30).ceil(); i++) {
        int hora = horaInicial;
        int minuto = minutoInicial + (i * 30);
        if (minuto >= 60) { hora += minuto ~/ 60; minuto = minuto % 60; }
        horariosBloqueados.add('${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}');
      }
      print('🔒 Bloqueando horários: $horariosBloqueados');
      print('📝 Salvando em: agendamentos/$dataStr/$horario');
      final dataAgendamento = DateTime.now().toIso8601String();

      // ✅ Horário principal
      await _database.ref('agendamentos/$dataStr/$horario').set({
        'cliente_id': clienteId, 'cliente_nome': clienteNome,
        'cliente_email': clienteEmail, 'cliente_telefone': clienteTelefone,
        'servicos': servicos, 'tempo_total': tempoTotal, 'valor_total': valorTotal,
        'horarios_bloqueados': horariosBloqueados,
        'data_agendamento': dataAgendamento, 'status': 'confirmado',
      });

      // ✅ CORRIGIDO: horários bloqueados com TODOS os campos obrigatórios do Firebase
      for (int i = 1; i < horariosBloqueados.length; i++) {
        await _database.ref('agendamentos/$dataStr/${horariosBloqueados[i]}').set({
          'cliente_id': clienteId, 'cliente_nome': clienteNome,
          'cliente_email': clienteEmail, 'cliente_telefone': clienteTelefone,
          'servicos': servicos, 'tempo_total': tempoTotal, 'valor_total': valorTotal,
          'horarios_bloqueados': horariosBloqueados,
          'data_agendamento': dataAgendamento,
          'status': 'bloqueado', 'bloqueado_por': horario,
        });
      }

      // Histórico da cliente
      await (await _database.ref('clientes/$clienteId/agendamentos').push()).set({
        'data': dataStr, 'horario': horario,
        'horarios_bloqueados': horariosBloqueados, 'servicos': servicos,
        'tempo_total': tempoTotal, 'valor_total': valorTotal,
        'data_agendamento': dataAgendamento,
      });
      return true;
    } catch (e) { print('Erro ao criar agendamento: $e'); return false; }
  }

  // ==================== GERENCIAR AGENDAMENTOS ====================

  static Future<bool> remarcarAgendamento({
    required DateTime dataAtual, required String horarioAtual,
    required DateTime novaData, required String novoHorario,
  }) async {
    try {
      final dataAtualStr = '${dataAtual.day}-${dataAtual.month}-${dataAtual.year}';
      final novaDataStr = '${novaData.day}-${novaData.month}-${novaData.year}';
      final snapshot = await _database.ref('agendamentos/$dataAtualStr/$horarioAtual').get();
      if (!snapshot.exists) return false;
      final agendamento = Map<String, dynamic>.from(snapshot.value as Map);
      await _database.ref('agendamentos/$novaDataStr/$novoHorario').set(agendamento);
      await _database.ref('agendamentos/$dataAtualStr/$horarioAtual').remove();
      if (agendamento['horarios_bloqueados'] is List) {
        for (String h in agendamento['horarios_bloqueados']) {
          if (h != horarioAtual) await _database.ref('agendamentos/$dataAtualStr/$h').remove();
        }
      }
      final clienteId = agendamento['cliente_id'];
      final historicoSnapshot = await _database.ref('clientes/$clienteId/agendamentos').get();
      if (historicoSnapshot.exists) {
        String? idParaAtualizar;
        (historicoSnapshot.value as Map<dynamic, dynamic>).forEach((key, value) {
          if (value is Map && value['data'] == dataAtualStr && value['horario'] == horarioAtual) {
            idParaAtualizar = key.toString();
          }
        });
        if (idParaAtualizar != null) {
          await _database.ref('clientes/$clienteId/agendamentos/$idParaAtualizar').update({
            'data': novaDataStr, 'horario': novoHorario,
            'data_alteracao': DateTime.now().toIso8601String(),
          });
        }
      }
      return true;
    } catch (e) { print('Erro ao remarcar agendamento: $e'); return false; }
  }

  static Future<bool> excluirAgendamento({required DateTime data, required String horario}) async {
    try {
      final dataStr = '${data.day}-${data.month}-${data.year}';
      final snapshot = await _database.ref('agendamentos/$dataStr/$horario').get();
      if (!snapshot.exists) return false;
      final agendamento = Map<String, dynamic>.from(snapshot.value as Map);
      await _database.ref('agendamentos/$dataStr/$horario').remove();
      if (agendamento['horarios_bloqueados'] is List) {
        for (String h in agendamento['horarios_bloqueados']) {
          await _database.ref('agendamentos/$dataStr/$h').remove();
        }
      }
      final clienteId = agendamento['cliente_id'];
      final historicoSnapshot = await _database.ref('clientes/$clienteId/agendamentos').get();
      if (historicoSnapshot.exists) {
        String? idParaAtualizar;
        (historicoSnapshot.value as Map<dynamic, dynamic>).forEach((key, value) {
          if (value is Map && value['data'] == dataStr && value['horario'] == horario) {
            idParaAtualizar = key.toString();
          }
        });
        if (idParaAtualizar != null) {
          await _database.ref('clientes/$clienteId/agendamentos/$idParaAtualizar').update({
            'status': 'cancelado', 'data_cancelamento': DateTime.now().toIso8601String(),
          });
        }
      }
      return true;
    } catch (e) { print('Erro ao excluir agendamento: $e'); return false; }
  }

  // ==================== SERVIÇOS ====================

  static Future<List<ServicoModel>> carregarServicos() async {
    try {
      final snapshot = await _database.ref('servicos').get();
      if (!snapshot.exists) return [];
      final List<ServicoModel> servicos = [];
      (snapshot.value as Map<dynamic, dynamic>).forEach((key, value) {
        if (value is Map) servicos.add(ServicoModel.fromMap(key.toString(), Map<String, dynamic>.from(value)));
      });
      servicos.sort((a, b) => a.nome.compareTo(b.nome));
      return servicos;
    } catch (e) { print('Erro ao carregar serviços: $e'); return []; }
  }

  static Future<bool> salvarServico(ServicoModel servico) async {
    try {
      if (servico.id.isEmpty) {
        await _database.ref('servicos').push().set(servico.toMap());
      } else {
        await _database.ref('servicos/${servico.id}').update(servico.toMap());
      }
      return true;
    } catch (e) { print('Erro ao salvar serviço: $e'); return false; }
  }

  static Future<bool> excluirServico(String id) async {
    try { await _database.ref('servicos/$id').remove(); return true; }
    catch (e) { print('Erro ao excluir serviço: $e'); return false; }
  }

  // ==================== FEEDBACKS ====================

  static Future<List<Map<String, dynamic>>> carregarFeedbacks() async {
    try {
      final snapshot = await _database.ref('feedbacks_bruna').get();
      if (!snapshot.exists) return [];
      final List<Map<String, dynamic>> feedbacks = [];
      (snapshot.value as Map<dynamic, dynamic>).forEach((key, value) {
        if (value is Map) {
          final feedback = Map<String, dynamic>.from(value);
          feedback['id'] = key.toString();
          feedbacks.add(feedback);
        }
      });
      feedbacks.sort((a, b) => (b['data_feedback'] ?? '').compareTo(a['data_feedback'] ?? ''));
      return feedbacks;
    } catch (e) { print('Erro ao carregar feedbacks: $e'); return []; }
  }

  static Future<Map<String, dynamic>?> carregarFeedback(String id) async {
    try {
      final snapshot = await _database.ref('feedbacks_bruna/$id').get();
      if (!snapshot.exists) return null;
      return Map<String, dynamic>.from(snapshot.value as Map);
    } catch (e) { print('Erro ao carregar feedback: $e'); return null; }
  }

  // ==================== CONFIGURAÇÃO DA AGENDA ====================

  static Future<Map<String, dynamic>> carregarConfigAgenda() async {
    try {
      final snapshot = await _database.ref('config_agenda').get();
      if (!snapshot.exists) return {};
      return Map<String, dynamic>.from(snapshot.value as Map);
    } catch (e) { print('Erro ao carregar config agenda: $e'); return {}; }
  }

  static Future<bool> salvarConfigAgenda(Map<String, dynamic> config) async {
    try { await _database.ref('config_agenda').set(config); return true; }
    catch (e) { print('Erro ao salvar config agenda: $e'); return false; }
  }

  static Future<Map<String, dynamic>> carregarConfigAgendaMes(int ano, int mes) async {
    try {
      final mesKey = '$ano-${mes.toString().padLeft(2, '0')}';
      final snapshot = await _database.ref('config_agenda/$ano/$mesKey').get();
      if (!snapshot.exists) return {};
      return Map<String, dynamic>.from(snapshot.value as Map);
    } catch (e) { print('Erro ao carregar config agenda do mês: $e'); return {}; }
  }

  // ==================== GERAR HORÁRIOS DISPONÍVEIS ====================

  static Future<List<String>> gerarHorariosDisponiveis(DateTime data) async {
    try {
      final anoKey = data.year.toString();
      final mesKey = '${data.year}-${data.month.toString().padLeft(2, '0')}';
      final diaKey = data.day.toString().padLeft(2, '0');
      print('🔍 App buscando: config_agenda/$anoKey/$mesKey/$diaKey');
      final configSnapshot = await _database.ref('config_agenda/$anoKey/$mesKey/$diaKey').get();
      if (!configSnapshot.exists) { print('❌ Nenhum dado encontrado'); return []; }
      final config = Map<String, dynamic>.from(configSnapshot.value as Map);
      print('✅ Config encontrada: $config');
      if (config['ativo'] != true) return [];
      final horariosBase = config['horarios'];
      if (horariosBase is! List) return [];
      final dataStr = '${data.day}-${data.month}-${data.year}';
      final agendamentosSnapshot = await _database.ref('agendamentos/$dataStr').get();
      final agendamentos = agendamentosSnapshot.exists
          ? Map<String, dynamic>.from(agendamentosSnapshot.value as Map) : {};
      final List<String> horariosDisponiveis = [];
      for (String horario in horariosBase) {
        // ✅ Pular se confirmado ou bloqueado
        if (agendamentos.containsKey(horario)) {
          final ag = agendamentos[horario];
          if (ag is Map && (ag['status'] == 'confirmado' || ag['status'] == 'bloqueado')) continue;
        }
        bool isBloqueado = false;
        for (var ag in agendamentos.values) {
          if (ag is Map && ag['horarios_bloqueados'] is List) {
            if ((ag['horarios_bloqueados'] as List).contains(horario)) { isBloqueado = true; break; }
          }
        }
        if (!isBloqueado) horariosDisponiveis.add(horario);
      }
      print('📋 Horários disponíveis: $horariosDisponiveis');
      return horariosDisponiveis;
    } catch (e) { print('❌ Erro ao gerar horários: $e'); return []; }
  }
}