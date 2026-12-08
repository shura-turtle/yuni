import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/yuni_models.dart';

/// Pure Supabase data layer for Event Requests & High Privilege Approval.
class EventService {
  const EventService();

  Future<({List<CampusEvent> events, Set<String> registeredIds})> fetchAll(
    SupabaseClient sb,
    String currentUid,
  ) async {
    final rows = await sb
        .from('campus_events')
        .select()
        .order('created_at', ascending: false);

    final events = (rows as List).map((r) {
      final rawTiers = r['prize_tiers'];
      final prizeTiers = <Map<String, String>>[];
      if (rawTiers is List) {
        for (final t in rawTiers) {
          if (t is Map) {
            prizeTiers.add({
              'rank': (t['rank'] ?? '').toString(),
              'reward': (t['reward'] ?? '').toString(),
            });
          }
        }
      }
      return CampusEvent(
        id: r['id'] as String,
        title: r['title'] as String? ?? 'Campus Event',
        type: r['type'] as String? ?? 'Tech',
        campus: r['campus'] as String? ?? 'MIIT',
        date: r['date'] as String? ?? 'TBA',
        time: r['time'] as String? ?? '10:00 AM',
        host: r['host'] as String? ?? 'Student Club',
        place: r['place'] as String? ?? 'Main Campus',
        feeMmk: (r['fee_mmk'] as num?)?.toInt() ?? 0,
        prizeLabel: r['prize_label'] as String? ?? '50 PTS',
        detail: r['detail'] as String? ?? '',
        agenda: r['agenda'] as String? ?? '',
        requesterId: r['requester_id'] as String? ?? '',
        requesterName: r['requester_name'] as String? ?? 'Student',
        status: r['status'] as String? ?? 'pending',
        imageUrl: r['image_url'] as String?,
        isBillboard: r['is_billboard'] as bool? ?? false,
        entryPoints: (r['entry_points'] as num?)?.toInt() ?? 0,
        participationMode: (r['participation_mode'] as String?) ?? 'individual',
        prizeTiers: prizeTiers,
      );
    }).toList();

    final regRows = await sb
        .from('event_registrations')
        .select('event_id')
        .eq('student_id', currentUid);

    final regIds =
        (regRows as List).map((r) => r['event_id'] as String).toSet();

    return (events: events, registeredIds: regIds);
  }

  Future<void> submitRequest(
    SupabaseClient sb, {
    required String requesterId,
    required String requesterName,
    required String title,
    required String type,
    required String campus,
    required String date,
    required String time,
    required String host,
    required String place,
    required int feeMmk,
    required String prizeLabel,
    required String detail,
    required String agenda,
    String? imageUrl,
    bool isBillboard = false,
    String status = 'pending',
    int entryPoints = 0,
    String participationMode = 'individual',
    List<Map<String, String>> prizeTiers = const [],
  }) async {
    await sb.from('campus_events').insert({
      'requester_id': requesterId,
      'requester_name': requesterName,
      'title': title.trim(),
      'type': type.trim(),
      'campus': campus.trim(),
      'date': date.trim(),
      'time': time.trim(),
      'host': host.trim(),
      'place': place.trim(),
      'fee_mmk': feeMmk,
      'prize_label': prizeLabel.trim(),
      'detail': detail.trim(),
      'agenda': agenda.trim(),
      if (imageUrl != null && imageUrl.isNotEmpty) 'image_url': imageUrl,
      'is_billboard': isBillboard,
      'status': status,
      'entry_points': entryPoints,
      'participation_mode': participationMode,
      'prize_tiers': prizeTiers,
    });
  }

  Future<void> setBillboard(
    SupabaseClient sb,
    String eventId, {
    required bool isBillboard,
  }) async {
    await sb
        .from('campus_events')
        .update({'is_billboard': isBillboard})
        .eq('id', eventId);
  }

  Future<void> reviewEvent(
    SupabaseClient sb,
    String eventId, {
    required bool approve,
  }) async {
    await sb
        .from('campus_events')
        .update({'status': approve ? 'approved' : 'rejected'})
        .eq('id', eventId);
  }

  Future<void> deleteEvent(SupabaseClient sb, String eventId) async {
    await sb.from('campus_events').delete().eq('id', eventId);
  }

  Future<void> registerStudent(
    SupabaseClient sb, {
    required String eventId,
    required String studentId,
    required String studentName,
    required String ticketCode,
    String studentUsername = '',
    String? teamId,
    String? teamName,
  }) async {
    final payload = <String, dynamic>{
      'event_id': eventId,
      'student_id': studentId,
      'student_name': studentName,
      'ticket_code': ticketCode,
      'student_username': studentUsername,
      'team_id': teamId,
      'team_name': teamName,
    };
    // For team registrations, conflict is on (event_id, team_id) partial unique.
    // For individuals, conflict is on (event_id, student_id).
    final onConflict = teamId != null ? 'event_id,team_id' : 'event_id,student_id';
    await sb.from('event_registrations').upsert(payload, onConflict: onConflict);
  }

  Future<List<EventRegistration>> fetchRegistrations(
    SupabaseClient sb,
    String eventId,
  ) async {
    final rows = await sb
        .from('event_registrations')
        .select()
        .eq('event_id', eventId)
        .order('created_at', ascending: true);

    return (rows as List).map((r) {
      final created = r['created_at'];
      return EventRegistration(
        id: (r['id'] ?? '').toString(),
        eventId: (r['event_id'] ?? '').toString(),
        studentId: (r['student_id'] ?? '').toString(),
        studentName: (r['student_name'] as String?) ?? 'Student',
        studentUsername: (r['student_username'] as String?) ?? '',
        teamId: r['team_id'] as String?,
        teamName: r['team_name'] as String?,
        ticketCode: (r['ticket_code'] as String?) ?? '',
        createdAt: created is String ? DateTime.tryParse(created) : null,
      );
    }).toList();
  }
}
