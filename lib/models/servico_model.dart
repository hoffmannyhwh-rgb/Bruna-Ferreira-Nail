class ServicoModel {
  final String id;
  final String nome;
  final String? descricao;
  final double preco;
  final int tempo; // em minutos
  final bool ativo;

  ServicoModel({
    required this.id,
    required this.nome,
    this.descricao,
    required this.preco,
    required this.tempo,
    this.ativo = true,
  });

  factory ServicoModel.fromMap(String id, Map<String, dynamic> map) {
    return ServicoModel(
      id: id,
      nome: map['nome'] ?? '',
      descricao: map['descricao'],
      preco: (map['preco'] ?? 0).toDouble(),
      tempo: map['tempo'] ?? 60,
      ativo: map['ativo'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
      'tempo': tempo,
      'ativo': ativo,
    };
  }
}