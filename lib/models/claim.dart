class Claim {
  final int id;
  final int claimantId;
  final String title;
  final String description;

  const Claim({
    required this.id,
    required this.claimantId,
    required this.title,
    required this.description,
  });

  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      id: json['id'] as int,
      claimantId: json['userId'] as int,
      title: json['title'] as String,
      description: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': claimantId,
      'title': title,
      'body': description,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Claim &&
        other.id == id &&
        other.claimantId == claimantId &&
        other.title == title &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        claimantId.hashCode ^
        title.hashCode ^
        description.hashCode;
  }

  @override
  String toString() {
    return 'Claim(id: $id, claimantId: $claimantId, title: $title, description: $description)';
  }
}