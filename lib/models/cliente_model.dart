class ClienteModel {
  final String uid;
  final String nome;
  final String email;
  final String telefone;
  final String? estilo;
  final String? formato;
  final String? coresFavoritas;
  final String? bebida;
  final String? musica;
  final String? aniversario;
  final String? dataComemorativa;
  final String? comoConheceu;
  final bool? autorizaFotos;
  final String? dataCadastro;
  final Map<String, dynamic>? agendamentos;

  ClienteModel({
    required this.uid,
    required this.nome,
    required this.email,
    required this.telefone,
    this.estilo,
    this.formato,
    this.coresFavoritas,
    this.bebida,
    this.musica,
    this.aniversario,
    this.dataComemorativa,
    this.comoConheceu,
    this.autorizaFotos,
    this.dataCadastro,
    this.agendamentos,
  });

  // Criar objeto a partir do Map do Firebase
  factory ClienteModel.fromMap(String uid, Map<String, dynamic> map) {
    return ClienteModel(
      uid: uid,
      nome: map['nome'] ?? '',
      email: map['email'] ?? '',
      telefone: map['telefone'] ?? '',
      estilo: map['estilo'],
      formato: map['formato'],
      coresFavoritas: map['cores_favoritas'],
      bebida: map['bebida'],
      musica: map['musica'],
      aniversario: map['aniversario'],
      dataComemorativa: map['data_comemorativa'],
      comoConheceu: map['como_conheceu'],
      autorizaFotos: map['autoriza_fotos'],
      dataCadastro: map['data_cadastro'],
      agendamentos: map['agendamentos'] != null 
          ? Map<String, dynamic>.from(map['agendamentos']) 
          : null,
    );
  }

  // Converter objeto para Map (para salvar no Firebase)
  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'estilo': estilo,
      'formato': formato,
      'cores_favoritas': coresFavoritas,
      'bebida': bebida,
      'musica': musica,
      'aniversario': aniversario,
      'data_comemorativa': dataComemorativa,
      'como_conheceu': comoConheceu,
      'autoriza_fotos': autorizaFotos,
      'data_cadastro': dataCadastro,
    };
  }
}