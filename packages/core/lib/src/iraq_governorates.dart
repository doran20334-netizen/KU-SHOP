class KuGovernorate {
  final String id;
  final String nameAr;
  final String nameEn;
  final int standardShippingIqd;
  final int expressShippingIqd;

  const KuGovernorate({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.standardShippingIqd,
    required this.expressShippingIqd,
  });

  String label({required bool isArabic}) => isArabic ? nameAr : nameEn;
}

const List<KuGovernorate> kKuIraqGovernorates = [
  KuGovernorate(id: 'baghdad', nameAr: 'بغداد', nameEn: 'Baghdad', standardShippingIqd: 4000, expressShippingIqd: 6000),
  KuGovernorate(id: 'basra', nameAr: 'البصرة', nameEn: 'Basra', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'erbil', nameAr: 'أربيل', nameEn: 'Erbil', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'ninawa', nameAr: 'نينوى (الموصل)', nameEn: 'Nineveh (Mosul)', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'najaf', nameAr: 'النجف', nameEn: 'Najaf', standardShippingIqd: 5000, expressShippingIqd: 7500),
  KuGovernorate(id: 'karbala', nameAr: 'كربلاء', nameEn: 'Karbala', standardShippingIqd: 5000, expressShippingIqd: 7500),
  KuGovernorate(id: 'sulaymaniyah', nameAr: 'السليمانية', nameEn: 'Sulaymaniyah', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'babil', nameAr: 'بابل', nameEn: 'Babil', standardShippingIqd: 5000, expressShippingIqd: 7000),
  KuGovernorate(id: 'kirkuk', nameAr: 'كركوك', nameEn: 'Kirkuk', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'dhi_qar', nameAr: 'ذي قار', nameEn: 'Dhi Qar', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'anbar', nameAr: 'الأنبار', nameEn: 'Anbar', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'diyala', nameAr: 'ديالى', nameEn: 'Diyala', standardShippingIqd: 5000, expressShippingIqd: 7000),
  KuGovernorate(id: 'saladin', nameAr: 'صلاح الدين', nameEn: 'Saladin', standardShippingIqd: 5000, expressShippingIqd: 7500),
  KuGovernorate(id: 'wasit', nameAr: 'واسط', nameEn: 'Wasit', standardShippingIqd: 5000, expressShippingIqd: 7500),
  KuGovernorate(id: 'muthanna', nameAr: 'المثنى', nameEn: 'Muthanna', standardShippingIqd: 6000, expressShippingIqd: 9000),
  KuGovernorate(id: 'qadisiyyah', nameAr: 'القادسية', nameEn: 'Al-Qadisiyyah', standardShippingIqd: 5000, expressShippingIqd: 7500),
  KuGovernorate(id: 'maysan', nameAr: 'ميسان', nameEn: 'Maysan', standardShippingIqd: 5000, expressShippingIqd: 8000),
  KuGovernorate(id: 'dohuk', nameAr: 'دهوك', nameEn: 'Dohuk', standardShippingIqd: 6000, expressShippingIqd: 9000),
];
