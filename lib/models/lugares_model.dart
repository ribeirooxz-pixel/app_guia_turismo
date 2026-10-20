class LugaresModel {
  int? id;
  String nome;
  double latitude;
  double longitude;
  String descricao;
  String? categoria;

  LugaresModel({
    required this.nome,
    required this.latitude,
    required this.longitude,
    this.descricao = '',
    this.categoria = "Geral",
    this.id,
  });

  // Vem da API como JSON e converte em Map
  factory LugaresModel.fromJson(Map<String, dynamic> json) {
    return LugaresModel(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      categoria: json['categoria'] is Map
          ? (json['categoria'] as Map)['nome']?.toString()
          : json['categoria']?.toString(),
      descricao: json['descricao'] ?? "",
      
    );
  }

  // converte em json para enviar para a API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'latitude': latitude,
      'longitude': longitude,
      'categoria': categoria,
      'descricao': descricao,
    };
  }
}
