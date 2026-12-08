import 'package:flutter/foundation.dart';

/// Account privilege level for the demo/debug session.
enum YuniRole { student, highPrivilege }

/// Main bottom-dock tabs in Yuni.
enum YuniTab { discover, events, teams, chat, wallet, profile }

/// Secondary views reachable from Wallet & Profile shortcuts.
enum WalletSubView {
  money,
  points,
  exchange,
  history,
  tickets,
  awards,
  rewards,
  widgets,
}

/// Shared navigation callback injected by main.dart so sibling screens
/// never import each other directly.
typedef YuniNavigator = void Function(
  YuniTab tab, {
  WalletSubView? walletSubView,
});

/// Represents an on-campus or inter-university event (pending/approved/rejected).
@immutable
class CampusEvent {
  final String id;
  final String title;
  final String type;
  final String campus;
  final String date;
  final String time;
  final String host;
  final String place;
  final int feeMmk;
  final String prizeLabel;
  final String detail;
  final String agenda;
  final String requesterId;
  final String requesterName;
  final String status; // pending | approved | rejected
  final String? imageUrl;
  final bool isBillboard;
  final int entryPoints;
  final String participationMode; // individual | team
  final List<Map<String, String>> prizeTiers;

  const CampusEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.campus,
    required this.date,
    required this.time,
    required this.host,
    required this.place,
    required this.feeMmk,
    required this.prizeLabel,
    required this.detail,
    required this.agenda,
    this.requesterId = '',
    this.requesterName = 'Student',
    this.status = 'approved',
    this.imageUrl,
    this.isBillboard = false,
    this.entryPoints = 0,
    this.participationMode = 'individual',
    this.prizeTiers = const [],
  });
}

/// A student's (or team's) registration record for an event.
@immutable
class EventRegistration {
  final String id;
  final String eventId;
  final String studentId;
  final String studentName;
  final String studentUsername;
  final String? teamId;
  final String? teamName;
  final String ticketCode;
  final DateTime? createdAt;

  const EventRegistration({
    required this.id,
    required this.eventId,
    required this.studentId,
    required this.studentName,
    this.studentUsername = '',
    this.teamId,
    this.teamName = '',
    required this.ticketCode,
    this.createdAt,
  });
}

/// Represents a hardware gadget available to rent and/or buy outright.
@immutable
class GearItem {
  final String id;
  final String ownerId;
  final String ownerName;
  final String name;
  final String description;
  final String? imageUrl;
  final String pickupPlace;
  final int rentPointsPerDay;
  final int rentMmkPerDay;
  final int buyPriceMmk;
  final int buyPoints;
  final int stockQty;
  final bool isForRent;
  final bool isForBuy;

  const GearItem({
    required this.id,
    required this.name,
    required this.pickupPlace,
    required this.description,
    this.ownerId = '',
    this.ownerName = 'High Privilege',
    this.imageUrl,
    this.rentPointsPerDay = 10,
    this.rentMmkPerDay = 1000,
    this.buyPriceMmk = 0,
    this.buyPoints = 0,
    this.stockQty = 1,
    this.isForRent = true,
    this.isForBuy = false,
  });

  int get holdPoints => rentPointsPerDay;
  String get durationLabel => 'per day';
}

/// Represents a date-range hardware rental booking.
@immutable
class GearBooking {
  final String id;
  final String gearId;
  final String gearName;
  final String studentId;
  final String studentName;
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final int totalPoints;
  final int totalMmk;
  final String paymentMethod; // points | mmk
  final String status; // confirmed | returned | cancelled

  const GearBooking({
    required this.id,
    required this.gearId,
    required this.gearName,
    required this.studentId,
    required this.studentName,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.totalPoints,
    required this.totalMmk,
    required this.paymentMethod,
    required this.status,
  });
}

/// Represents an outright hardware purchase order.
@immutable
class GearOrder {
  final String id;
  final String gearId;
  final String gearName;
  final String buyerId;
  final String buyerName;
  final int qty;
  final int totalMmk;
  final int totalPoints;
  final String paymentMethod; // mmk | points
  final String status; // pending | confirmed | cancelled

  const GearOrder({
    required this.id,
    required this.gearId,
    required this.gearName,
    required this.buyerId,
    required this.buyerName,
    required this.qty,
    required this.totalMmk,
    this.totalPoints = 0,
    this.paymentMethod = 'mmk',
    required this.status,
  });
}

/// Represents a student project team recruiting collaborators.
@immutable
class TeamOpening {
  final String id;
  final String teamName;
  final String roleNeeded;
  final String campusLabel;
  final String summary;
  final String category;
  final String? logoUrl;
  final int maxMembers;
  final String ownerId;
  final String ownerName;
  final int memberCount;

  const TeamOpening({
    required this.id,
    required this.teamName,
    required this.roleNeeded,
    required this.campusLabel,
    required this.summary,
    this.category = 'Hackathon',
    this.logoUrl,
    this.maxMembers = 4,
    this.ownerId = 'seed-owner',
    this.ownerName = 'Campus Host',
    this.memberCount = 1,
  });
}

/// Represents a confirmed member inside a team roster.
@immutable
class TeamMember {
  final String id;
  final String teamId;
  final String userId;
  final String memberName;
  final String role;

  const TeamMember({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.memberName,
    this.role = 'Member',
  });
}

/// Represents a student's join request for a team.
@immutable
class TeamJoinRequest {
  final String id;
  final String teamId;
  final String requesterId;
  final String requesterName;
  final String note;
  final String status; // pending | approved | rejected

  const TeamJoinRequest({
    required this.id,
    required this.teamId,
    required this.requesterId,
    required this.requesterName,
    this.note = '',
    this.status = 'pending',
  });
}

/// Represents a campus perk/reward redeemable with School Points.
@immutable
class RewardItem {
  final String id;
  final String name;
  final int costPoints;
  final String pickupPlace;

  const RewardItem({
    required this.id,
    required this.name,
    required this.costPoints,
    required this.pickupPlace,
  });
}

/// Immutable transaction row displayed in the Activity ledger.
@immutable
class LedgerEntry {
  final String id;
  final String label;
  final String amountDisplay;
  final bool isCredit;

  const LedgerEntry({
    required this.id,
    required this.label,
    required this.amountDisplay,
    required this.isCredit,
  });
}

/// Authenticated student / high-privilege profile metadata.
@immutable
class YuniUser {
  final String id;
  final String name;
  final String campus;
  final String major;
  final String studentTag;
  final int level;
  final int baseXp;

  const YuniUser({
    required this.id,
    required this.name,
    required this.campus,
    required this.major,
    required this.studentTag,
    required this.level,
    required this.baseXp,
  });
}

/// Social profile synced for May Lin / Mya May and students on Yuni.
@immutable
class StudentProfile {
  final String id;
  final String username;
  final String displayName;
  final String campus;
  final String major;
  final String studentTag;
  final String? avatarUrl;
  final int points;
  final String email;
  final String role;

  const StudentProfile({
    required this.id,
    required this.username,
    required this.displayName,
    this.campus = 'MIIT',
    this.major = '',
    this.studentTag = '',
    this.avatarUrl,
    this.points = 0,
    this.email = '',
    this.role = 'student',
  });

  String get handle => username.isNotEmpty ? '@$username' : '@student';
  String get bio => studentTag;

  factory StudentProfile.fromMap(Map<String, dynamic> row) {
    final name = row['display_name'] as String? ?? 'Student';
    final rawUser = (row['username'] as String? ?? '').trim();
    return StudentProfile(
      id: row['id'] as String? ?? '',
      username: rawUser.isNotEmpty
          ? rawUser
          : name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
      displayName: name,
      campus: row['campus'] as String? ?? 'MIIT',
      major: row['major'] as String? ?? '',
      studentTag: row['bio'] as String? ?? '',
      avatarUrl: row['avatar_url'] as String?,
      points: (row['points'] as num?)?.toInt() ?? 0,
      email: row['email'] as String? ?? '',
      role: row['role'] as String? ?? 'student',
    );
  }
}

/// Friend relationship between two students.
@immutable
class Friendship {
  final String id;
  final String requesterId;
  final String addresseeId;
  final String status; // pending | accepted | declined

  const Friendship({
    required this.id,
    required this.requesterId,
    required this.addresseeId,
    required this.status,
  });

  factory Friendship.fromMap(Map<String, dynamic> row) {
    return Friendship(
      id: row['id'] as String? ?? '',
      requesterId: row['requester_id'] as String? ?? '',
      addresseeId: row['addressee_id'] as String? ?? '',
      status: row['status'] as String? ?? 'pending',
    );
  }
}

/// Direct 1-on-1 chat message.
@immutable
class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String body;
  final bool isRead;
  final bool isPending;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.body,
    required this.isRead,
    this.isPending = false,
    required this.createdAt,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> row) {
    return ChatMessage(
      id: row['id'] as String? ?? '',
      senderId: row['sender_id'] as String? ?? '',
      receiverId: row['receiver_id'] as String? ?? '',
      body: row['body'] as String? ?? '',
      isRead: row['is_read'] as bool? ?? false,
      isPending: false,
      createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// User-created Group Chat with shareable invite link/code.
@immutable
class ChatGroup {
  final String id;
  final String name;
  final String description;
  final String inviteCode;
  final String creatorId;
  final String creatorName;
  final String? avatarUrl;
  final int memberCount;

  const ChatGroup({
    required this.id,
    required this.name,
    this.description = '',
    required this.inviteCode,
    required this.creatorId,
    this.creatorName = 'Student',
    this.avatarUrl,
    this.memberCount = 1,
  });

  String get inviteLink => 'yuni://join/$inviteCode';

  factory ChatGroup.fromMap(Map<String, dynamic> row, {int memberCount = 1}) {
    return ChatGroup(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? 'Group Chat',
      description: row['description'] as String? ?? '',
      inviteCode: row['invite_code'] as String? ?? '',
      creatorId: row['creator_id'] as String? ?? '',
      creatorName: row['creator_name'] as String? ?? 'Student',
      avatarUrl: row['avatar_url'] as String?,
      memberCount: memberCount,
    );
  }
}

/// Group Chat message.
@immutable
class GroupMessage {
  final String id;
  final String teamId;
  final String senderId;
  final String senderName;
  final String body;
  final bool isPending;
  final DateTime createdAt;

  const GroupMessage({
    required this.id,
    required this.teamId,
    required this.senderId,
    required this.senderName,
    required this.body,
    this.isPending = false,
    required this.createdAt,
  });

  factory GroupMessage.fromMap(Map<String, dynamic> row) {
    return GroupMessage(
      id: row['id'] as String? ?? '',
      teamId: (row['group_id'] ?? row['team_id']) as String? ?? '',
      senderId: row['sender_id'] as String? ?? '',
      senderName: row['sender_name'] as String? ?? 'Student',
      body: row['body'] as String? ?? '',
      isPending: false,
      createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
