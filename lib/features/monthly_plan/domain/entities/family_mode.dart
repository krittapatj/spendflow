enum FamilyMode {
  offset('offset'),
  transfer('transfer'),
  selfPaid('self_paid');

  const FamilyMode(this.value);

  final String value;

  String get label => switch (this) {
    FamilyMode.offset => 'หักเงินสนับสนุน',
    FamilyMode.transfer => 'รับเงินและชำระคืนแยกกัน',
    FamilyMode.selfPaid => 'จ่ายด้วยตัวเองทั้งหมด',
  };

  String get description => switch (this) {
    FamilyMode.offset => 'นำค่าใช้จ่ายที่ครอบครัวออกให้มาหักจากเงินสนับสนุน',
    FamilyMode.transfer => 'รับเงินสนับสนุนเต็มจำนวนและชำระค่าใช้จ่ายคืนแยกกัน',
    FamilyMode.selfPaid => 'รับผิดชอบค่าใช้จ่ายทั้งหมดด้วยตัวเอง',
  };

  static FamilyMode fromValue(String value) {
    return values.firstWhere(
      (mode) => mode.value == value,
      orElse: () => throw FormatException('Invalid family mode', value),
    );
  }
}
