/// 程序员计算器位移模式
enum ShiftType {
  /// 算术移位 (Lsh / Rsh)
  arithmetic,

  /// 逻辑移位 (Lsh / RshL)
  logical,

  /// 旋转循环移位 (RoL / RoR)
  rotate,

  /// 带进位旋转循环移位 (RoLC / RoRC)
  rotateCarry,
}
