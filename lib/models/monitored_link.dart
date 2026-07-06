enum LinkStatus { unknown, online, slow, offline }

class MonitoredLink {
  final String id;
  String name;
  String url;
  int timeoutMs;
  int intervalSeconds;
  bool enabled;
  LinkStatus status;
  int? lastResponseMs;
  DateTime? lastCheckedAt;
  String? lastError;

  MonitoredLink({
    required this.id,
    required this.name,
    required this.url,
    this.timeoutMs = 5000,
    this.intervalSeconds = 60,
    this.enabled = true,
    this.status = LinkStatus.unknown,
    this.lastResponseMs,
    this.lastCheckedAt,
    this.lastError,
  });

  factory MonitoredLink.fromJson(Map<String, dynamic> json) => MonitoredLink(
        id: json['id'] as String,
        name: json['name'] as String,
        url: json['url'] as String,
        timeoutMs: json['timeoutMs'] as int? ?? 5000,
        intervalSeconds: json['intervalSeconds'] as int? ?? 60,
        enabled: json['enabled'] as bool? ?? true,
        status: LinkStatus.values[json['status'] as int? ?? 0],
        lastResponseMs: json['lastResponseMs'] as int?,
        lastCheckedAt: json['lastCheckedAt'] != null
            ? DateTime.parse(json['lastCheckedAt'] as String)
            : null,
        lastError: json['lastError'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
        'timeoutMs': timeoutMs,
        'intervalSeconds': intervalSeconds,
        'enabled': enabled,
        'status': status.index,
        'lastResponseMs': lastResponseMs,
        'lastCheckedAt': lastCheckedAt?.toIso8601String(),
        'lastError': lastError,
      };
}
