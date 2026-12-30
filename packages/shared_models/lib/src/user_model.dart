enum KuUserRole {
  customer('customer', 'عميل', 'Customer'),
  merchant('merchant', 'تاجر', 'Merchant'),
  admin('admin', 'مشرف', 'Admin'),
  superAdmin('super_admin', 'مدير عام', 'Super Admin');

  final String value;
  final String labelAr;
  final String labelEn;

  const KuUserRole(this.value, this.labelAr, this.labelEn);

  bool get isAdminLevel => this == admin || this == superAdmin;

  static KuUserRole fromString(String? raw) {
    return KuUserRole.values.firstWhere(
      (r) => r.value == raw,
      orElse: () => KuUserRole.customer,
    );
  }
}

class KuUser {
  final String uid;
  final String publicId;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final KuUserRole role;
  final String status; // 'active' | 'suspended'
  final String defaultGovernorate;
  final DateTime? createdAt;

  const KuUser({
    required this.uid,
    this.publicId = '',
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.role = KuUserRole.customer,
    this.status = 'active',
    this.defaultGovernorate = 'baghdad',
    this.createdAt,
  });

  bool get isSuspended => status == 'suspended';

  factory KuUser.fromMap(String uid, Map<String, dynamic> map) {
    return KuUser(
      uid: uid,
      publicId: (map['publicId'] as String?) ?? '',
      fullName: (map['fullName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      avatarUrl: map['avatarUrl'] as String?,
      role: KuUserRole.fromString(map['role'] as String?),
      status: (map['status'] as String?) ?? 'active',
      defaultGovernorate: (map['defaultGovernorate'] as String?) ?? 'baghdad',
    );
  }

  Map<String, dynamic> toMap() => {
        'publicId': publicId,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'role': role.value,
        'status': status,
        'defaultGovernorate': defaultGovernorate,
      };

  KuUser copyWith({
    String? publicId,
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    KuUserRole? role,
    String? status,
    String? defaultGovernorate,
  }) {
    return KuUser(
      uid: uid,
      publicId: publicId ?? this.publicId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      status: status ?? this.status,
      defaultGovernorate: defaultGovernorate ?? this.defaultGovernorate,
      createdAt: createdAt,
    );
  }
}
