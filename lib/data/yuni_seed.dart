import '../models/yuni_models.dart';

/// Clean starter seed with zero dummy events, teams, or gear listings.
class YuniSeed {
  const YuniSeed._();

  static const YuniUser defaultUser = YuniUser(
    id: 'stu-maylin',
    name: 'May Lin',
    campus: 'MIIT',
    major: 'Computer Science',
    studentTag: 'Campus Builder · #YU-0418',
    level: 7,
    baseXp: 620,
  );

  static const List<CampusEvent> events = <CampusEvent>[];
  static const List<GearItem> gear = <GearItem>[];
  static const List<TeamOpening> teams = <TeamOpening>[];

  static const List<RewardItem> rewards = [
    RewardItem(
      id: 'rew-sensor',
      name: 'Sensor pack',
      costPoints: 60,
      pickupPlace: 'Open Lab desk',
    ),
    RewardItem(
      id: 'rew-print',
      name: 'Print credit',
      costPoints: 25,
      pickupPlace: 'Design studio',
    ),
    RewardItem(
      id: 'rew-workshop',
      name: 'Workshop supplies',
      costPoints: 45,
      pickupPlace: 'Maker lab',
    ),
  ];

  static const List<LedgerEntry> initialLedger = [
    LedgerEntry(
      id: 'led-init-pts',
      label: 'Welcome allocation',
      amountDisplay: '+120 pts',
      isCredit: true,
    ),
    LedgerEntry(
      id: 'led-init-mmk',
      label: 'Opening balance',
      amountDisplay: '+10,000 MMK',
      isCredit: true,
    ),
  ];
}
