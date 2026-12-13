enum ConnectionStatus {
  pendingIncoming,
  pendingOutgoing,
  connected,
  suggested,
}

class NetworkPeer {
  const NetworkPeer({
    required this.id,
    required this.fullName,
    required this.headline,
    required this.university,
    required this.location,
    required this.role,
    required this.initials,
    required this.colorValue,
    required this.mutualConnections,
    required this.sharedSkills,
    required this.status,
    required this.reason,
  });

  final String id;
  final String fullName;
  final String headline;
  final String university;
  final String location;
  final String role; // Student, Alumni Mentor, Recruiter
  final String initials;
  final int colorValue;
  final int mutualConnections;
  final List<String> sharedSkills;
  final ConnectionStatus status;
  final String reason;

  NetworkPeer copyWith({ConnectionStatus? status}) {
    return NetworkPeer(
      id: id,
      fullName: fullName,
      headline: headline,
      university: university,
      location: location,
      role: role,
      initials: initials,
      colorValue: colorValue,
      mutualConnections: mutualConnections,
      sharedSkills: sharedSkills,
      status: status ?? this.status,
      reason: reason,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'headline': headline,
        'university': university,
        'location': location,
        'role': role,
        'initials': initials,
        'colorValue': colorValue,
        'mutualConnections': mutualConnections,
        'sharedSkills': sharedSkills,
        'status': status.name,
        'reason': reason,
      };

  factory NetworkPeer.fromMap(Map<String, dynamic> map) {
    return NetworkPeer(
      id: (map['id'] ?? '') as String,
      fullName: (map['fullName'] ?? '') as String,
      headline: (map['headline'] ?? '') as String,
      university: (map['university'] ?? '') as String,
      location: (map['location'] ?? '') as String,
      role: (map['role'] ?? 'Student') as String,
      initials: (map['initials'] ?? 'U') as String,
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF0A66C2,
      mutualConnections: (map['mutualConnections'] as num?)?.toInt() ?? 0,
      sharedSkills: ((map['sharedSkills'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      status: ConnectionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ConnectionStatus.suggested,
      ),
      reason: (map['reason'] ?? '') as String,
    );
  }
}
