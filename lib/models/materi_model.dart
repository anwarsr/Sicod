class MateriModel {
  final String id;
  final String title;
  final String description;
  final int order;
  final String iconName;
  final List<SubMateriModel> subMateris;

  MateriModel({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
    required this.iconName,
    required this.subMateris,
  });

  factory MateriModel.fromJson(Map<String, dynamic> json) {
    return MateriModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      order: json['order'] as int,
      iconName: json['iconName'] as String,
      subMateris: (json['subMateris'] as List<dynamic>)
          .map((e) => SubMateriModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'order': order,
      'iconName': iconName,
      'subMateris': subMateris.map((e) => e.toJson()).toList(),
    };
  }
}

class SubMateriModel {
  final String id;
  final String title;
  final List<ContentModel> contents;
  final String? codeExample;
  final String? codeExplanation;

  SubMateriModel({
    required this.id,
    required this.title,
    required this.contents,
    this.codeExample,
    this.codeExplanation,
  });

  factory SubMateriModel.fromJson(Map<String, dynamic> json) {
    return SubMateriModel(
      id: json['id'] as String,
      title: json['title'] as String,
      contents: (json['contents'] as List<dynamic>)
          .map((e) => ContentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      codeExample: json['codeExample'] as String?,
      codeExplanation: json['codeExplanation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'contents': contents.map((e) => e.toJson()).toList(),
      'codeExample': codeExample,
      'codeExplanation': codeExplanation,
    };
  }
}

class ContentModel {
  final String type; // 'text', 'code', 'image', 'list', 'note', 'warning'
  final String content;
  final String? language; // for code type
  final List<String>? items; // for list type

  ContentModel({
    required this.type,
    required this.content,
    this.language,
    this.items,
  });

  factory ContentModel.fromJson(Map<String, dynamic> json) {
    return ContentModel(
      type: json['type'] as String,
      content: json['content'] as String,
      language: json['language'] as String?,
      items: json['items'] != null ? List<String>.from(json['items']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'content': content,
      'language': language,
      'items': items,
    };
  }
}
