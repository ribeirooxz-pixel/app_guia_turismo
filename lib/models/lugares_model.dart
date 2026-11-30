const _baseUrlApi = 'https://guiaturismo.onrender.com';

class LugaresModel {
  int? id;
  String nome;
  double latitude;
  double longitude;
  String descricao;
  String? categoria;
  final List<String> fotos;

  LugaresModel({
    required this.nome,
    required this.latitude,
    required this.longitude,
    this.descricao = '',
    this.categoria = "Geral",
    this.id,
    this.fotos = const [],
  });

  /// Cria um lugar a partir do JSON recebido da API.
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
      fotos: _lerFotos(json),
    );
  }

  /// Confere se as coordenadas podem ser usadas no mapa.
  bool get temCoordenadas =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180 &&
      (latitude != 0 || longitude != 0);

  /// Converte os campos do lugar para JSON.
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

/// Extrai as URLs de fotos dos formatos aceitos pela API.
List<String> _lerFotos(Map<String, dynamic> json) {
  final urls = <String>{};
  for (final chave in [
    'fotos',
    'galeria',
    'imagens',
    'foto',
    'imagem',
    'foto_url',
    'url_foto',
    'urlFoto',
  ]) {
    _adicionarFotos(urls, json[chave]);
  }
  return urls.toList();
}

/// Procura URLs de foto em valores simples, listas e objetos aninhados.
void _adicionarFotos(Set<String> urls, dynamic valor) {
  if (valor is String && valor.trim().isNotEmpty) {
    final url = _normalizarUrlFoto(valor.trim());
    if (url != null) urls.add(url);
    return;
  }
  if (valor is List) {
    for (final item in valor) {
      _adicionarFotos(urls, item);
    }
    return;
  }
  if (valor is Map) {
    for (final chave in [
      'url',
      'url_foto',
      'urlFoto',
      'foto_url',
      'src',
      'caminho',
      'path',
      'foto',
      'imagem',
      'fotos',
      'galeria',
      'imagens',
    ]) {
      final conteudo = valor[chave];
      if (conteudo != null) {
        _adicionarFotos(urls, conteudo);
        return;
      }
    }
  }
}

/// Converte um caminho de foto em uma URL completa.
String? _normalizarUrlFoto(String valor) {
  final uri = Uri.tryParse(valor);
  if (uri == null) return null;
  if (uri.hasScheme) return uri.toString();
  if (valor.startsWith('//')) return 'https:$valor';
  return Uri.parse(_baseUrlApi).resolve(valor).toString();
}
