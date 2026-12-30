class KuFailure implements Exception {
  final String code;
  final String messageAr;
  final String messageEn;

  const KuFailure({
    required this.code,
    required this.messageAr,
    required this.messageEn,
  });

  String localized({required bool isArabic}) => isArabic ? messageAr : messageEn;

  @override
  String toString() => 'KuFailure($code): $messageEn';
}
