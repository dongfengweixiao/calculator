/// Helper class to add emoji icons to whimsical units based on Unit ID
class UnitIcons {
  /// Mapping of Unit IDs to their emoji icons.
  /// Unit IDs match the IDs defined in wincalc_engine `calc_manager_wrapper.cpp`.
  static const Map<int, String> _icons = {
    // Length whimsical units (category 0)
    180: '📎', // Paperclips
    181: '👋', // Hands
    182: '✈️', // Jumbo jets
    // Weight and Mass whimsical units (category 1)
    280: '❄️', // Snowflakes
    281: '⚽', // Soccer balls
    282: '🐘', // Elephants
    283: '🐳', // Whales
    // Energy whimsical units (category 3)
    480: '🔋', // Batteries
    481: '🍌', // Bananas
    482: '🍰', // Slice of cake
    // Area whimsical units (category 4)
    580: '👋', // Hands
    581: '📄', // Papers
    582: '🏟', // Soccer fields
    583: '🏰', // Castles
    584: '🏠', // Pyeong
    // Speed whimsical units (category 5)
    680: '🐢', // Turtles
    681: '🐴', // Horses
    682: '✈️', // Jets
    // Power whimsical units (category 7)
    780: '💡', // Light bulbs
    781: '🐴', // Horses
    782: '🚂', // Train engines
    // Data whimsical units (category 8)
    880: '💾', // Floppy disks
    881: '💿', // CDs
    882: '📀', // DVDs
    // Volume whimsical units (category 11)
    1220: '☕', // CoffeeCup (Metric cup)
    1221: '🛁', // Bathtub
    1222: '🏊', // SwimmingPool
  };

  /// Get the emoji icon for a unit ID, or empty string if none is defined.
  static String getIcon(int unitId) => _icons[unitId] ?? '';

  /// Check if a unit ID corresponds to a known whimsical unit.
  static bool isWhimsical(int unitId) => _icons.containsKey(unitId);
}
