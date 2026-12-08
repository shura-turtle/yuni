import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/gear_photo_picker.dart';
import '../widgets/yuni_art_backdrop.dart';
import '../widgets/yuni_calendar_picker.dart';
import 'profile_view_edit_screen.dart';
import 'team_detail_page.dart';

/// Events Hub showing High-Privilege approved events, plus a "+ Request event"
/// flow so students can submit events for High Privilege confirmation.
class EventsScreen extends StatefulWidget {
  final YuniStore store;
  final YuniNavigator onNavigate;
  final VoidCallback onOpenGear;

  const EventsScreen({
    super.key,
    required this.store,
    required this.onNavigate,
    required this.onOpenGear,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    const filters = [
      'All',
      'Esports',
      'Coding',
      'Robotics',
      'Hardware',
      'Design',
      'Tech Talk',
      'Sports',
      'Music & Culture',
      'MIIT',
      'UCSY',
      'UTYCC',
      'YTU',
      'Open to all universities',
      'My tickets',
    ];

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final approved = widget.store.events;
        final filtered = approved.where((e) {
          switch (_filter) {
            case 'All':
              return true;
            case 'MIIT':
            case 'UCSY':
            case 'UTYCC':
            case 'YTU':
              return e.campus.toUpperCase() == _filter;
            case 'Open to all universities':
              final c = e.campus.toLowerCase();
              return c == 'open to all universities' || c == 'inter-uni';
            case 'My tickets':
              return widget.store.registeredEventIds.contains(e.id);
            default:
              return e.type.toLowerCase() == _filter.toLowerCase();
          }
        }).toList();

        final myRequests = widget.store.myRequestedEvents;

        return RefreshIndicator(
          color: const Color(0xFF4F46E5),
          onRefresh: widget.store.fetchEvents,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Events',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openRequestEventSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Request event'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0F172A),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((f) {
                    final active = f == _filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: active,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Text(
                      _filter == 'My tickets'
                          ? 'No event tickets yet.'
                          : 'No approved events yet. Tap "Request event" to propose one!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                )
              else
                ...filtered.map((event) {
                  final reg =
                      widget.store.registeredEventIds.contains(event.id);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (event.imageUrl != null &&
                            event.imageUrl!.trim().isNotEmpty) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.network(
                                event.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            _categoryBadge(event.type),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${event.date} · ${event.campus}'.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          event.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${event.place} · ${event.prizeLabel}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            FilledButton(
                              onPressed: () => _openEventDetail(context, event),
                              style: FilledButton.styleFrom(
                                backgroundColor: reg
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF4F46E5),
                              ),
                              child:
                                  Text(reg ? 'View ticket' : 'Event details'),
                            ),
                            const Spacer(),
                            Text(
                              event.feeMmk == 0
                                  ? 'Free'
                                  : '${event.feeMmk} MMK',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: YuniColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

              if (myRequests.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'My Event Requests',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...myRequests.map((e) {
                  final isPending = e.status == 'pending';
                  final isApproved = e.status == 'approved';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isPending
                            ? const Color(0xFFFCA5A5)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${e.date} · ${e.place}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isApproved
                                ? const Color(0xFFD1FAE5)
                                : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            e.status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isApproved
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }

  void _openEventDetail(BuildContext context, CampusEvent event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventDetailPage(store: widget.store, event: event),
      ),
    );
  }

  Future<void> _openRequestEventSheet(BuildContext context) async {
    final msg = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => RequestEventPage(store: widget.store),
      ),
    );
    if (msg != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Widget _categoryBadge(String type) {
    final (IconData icon, Color fg, Color bg) = switch (type.toLowerCase()) {
      'esports' => (
          Icons.sports_esports_rounded,
          const Color(0xFF7C3AED),
          const Color(0xFFF3E8FF),
        ),
      'coding' => (
          Icons.code_rounded,
          const Color(0xFF4F46E5),
          const Color(0xFFEEF2FF),
        ),
      'robotics' => (
          Icons.smart_toy_rounded,
          const Color(0xFF047857),
          const Color(0xFFD1FAE5),
        ),
      'hardware' => (
          Icons.memory_rounded,
          const Color(0xFF0369A1),
          const Color(0xFFE0F2FE),
        ),
      'design' => (
          Icons.palette_rounded,
          const Color(0xFFBE185D),
          const Color(0xFFFCE7F3),
        ),
      'tech talk' => (
          Icons.mic_rounded,
          const Color(0xFFB45309),
          const Color(0xFFFEF3C7),
        ),
      'sports' => (
          Icons.sports_soccer_rounded,
          const Color(0xFFC2410C),
          const Color(0xFFFFEDD5),
        ),
      'music & culture' => (
          Icons.music_note_rounded,
          const Color(0xFFBE123C),
          const Color(0xFFFFE4E6),
        ),
      _ => (
          Icons.auto_awesome_rounded,
          const Color(0xFF334155),
          const Color(0xFFF1F5F9),
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            type.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: Color(0xFF64748B))),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

}

class _PrizeTierRow {
  _PrizeTierRow({String rank = '', String reward = ''})
      : rankCtrl = TextEditingController(text: rank),
        rewardCtrl = TextEditingController(text: reward);
  final TextEditingController rankCtrl;
  final TextEditingController rewardCtrl;
  void dispose() {
    rankCtrl.dispose();
    rewardCtrl.dispose();
  }
}

class RequestEventPage extends StatefulWidget {
  final YuniStore store;
  final bool isBillboard;

  const RequestEventPage({
    super.key,
    required this.store,
    this.isBillboard = false,
  });

  @override
  State<RequestEventPage> createState() => _RequestEventPageState();
}

class _RequestEventPageState extends State<RequestEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _hostCtrl = TextEditingController(text: 'MIIT Student Club');
  final _detailCtrl = TextEditingController();
  final _entryPointsCtrl = TextEditingController(text: '20');
  String _selectedType = 'Coding';
  String _selectedCampus = 'MIIT';
  String? _imageUrl;
  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  bool _busy = false;
  bool _tried = false;
  String? _err;

  // Entry & participation
  String _entryMode = 'free'; // free | points
  String _participationMode = 'individual'; // individual | team

  // Prize options
  String _prizePreset = '1st Only';
  final List<_PrizeTierRow> _tiers = [];

  @override
  void initState() {
    super.initState();
    _applyPrizePreset('1st Only');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _placeCtrl.dispose();
    _hostCtrl.dispose();
    _detailCtrl.dispose();
    _entryPointsCtrl.dispose();
    for (final t in _tiers) {
      t.dispose();
    }
    super.dispose();
  }

  void _applyPrizePreset(String preset) {
    for (final t in _tiers) {
      t.dispose();
    }
    _tiers.clear();
    _prizePreset = preset;
    switch (preset) {
      case '1st Only':
        _tiers.add(_PrizeTierRow(rank: '1st Place', reward: '500 PTS'));
        break;
      case '1 to 3':
        _tiers.add(_PrizeTierRow(rank: '1st Place', reward: '500 PTS'));
        _tiers.add(_PrizeTierRow(rank: '2nd Place', reward: '300 PTS'));
        _tiers.add(_PrizeTierRow(rank: '3rd Place', reward: '150 PTS'));
        break;
      case '1–3 & 4–10':
        _tiers.add(_PrizeTierRow(rank: '1st Place', reward: '500 PTS'));
        _tiers.add(_PrizeTierRow(rank: '2nd Place', reward: '300 PTS'));
        _tiers.add(_PrizeTierRow(rank: '3rd Place', reward: '150 PTS'));
        _tiers.add(_PrizeTierRow(rank: '4th–10th', reward: '50 PTS'));
        break;
      case 'Custom':
        _tiers.add(_PrizeTierRow(rank: '1st Place', reward: ''));
        break;
    }
  }

  List<Map<String, String>> _collectPrizeTiers() {
    return _tiers
        .map((t) => {
              'rank': t.rankCtrl.text.trim(),
              'reward': t.rewardCtrl.text.trim(),
            })
        .where((t) => t['rank']!.isNotEmpty || t['reward']!.isNotEmpty)
        .toList();
  }

  String _autoPrizeLabel(List<Map<String, String>> tiers) {
    if (tiers.isEmpty) return 'No prize';
    final first = tiers.first;
    final reward = (first['reward'] ?? '').trim();
    if (tiers.length == 1) return reward.isNotEmpty ? reward : (first['rank'] ?? 'Prize');
    final lastRank = (tiers.last['rank'] ?? '').toLowerCase();
    if (lastRank.contains('10')) {
      return reward.isNotEmpty ? '$reward · Top 10' : 'Top 10';
    }
    return reward.isNotEmpty ? '$reward · Top ${tiers.length}' : 'Top ${tiers.length}';
  }

  String _formatDateRange() {
    if (_startDate == null) return '';
    final s = YuniCalendarPicker.formatShort(_startDate!);
    if (_endDate == null ||
        (_endDate!.year == _startDate!.year &&
            _endDate!.month == _startDate!.month &&
            _endDate!.day == _startDate!.day)) {
      return s;
    }
    return '$s – ${YuniCalendarPicker.formatShort(_endDate!)}';
  }

  Future<void> _pickStartDate() async {
    final picked = await YuniCalendarPicker.pick(
      context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      title: 'Start date',
      accentColor: const Color(0xFFA78BFA),
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked;
      if (_endDate != null && _endDate!.isBefore(picked)) {
        _endDate = picked;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final base = _startDate ?? DateTime.now();
    final picked = await YuniCalendarPicker.pick(
      context,
      initialDate: _endDate ?? base,
      firstDate: base,
      title: 'End date',
      accentColor: const Color(0xFFF472B6),
    );
    if (picked == null) return;
    setState(() => _endDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _tried = true;
      _err = null;
    });
    if (_startDate == null) {
      setState(() {
        _err = 'Please select a Start date from the calendar.';
      });
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() {
        _err = 'Please fill required fields.';
      });
      return;
    }
    final tiers = _collectPrizeTiers();
    final entryPoints = _entryMode == 'points'
        ? (int.tryParse(_entryPointsCtrl.text.trim()) ?? 0)
        : 0;
    if (_entryMode == 'points' && entryPoints <= 0) {
      setState(() {
        _err = 'Enter a points amount for Points Entry.';
      });
      return;
    }
    setState(() => _busy = true);
    final msg = await widget.store.requestEvent(
      title: _titleCtrl.text,
      type: _selectedType,
      campus: _selectedCampus,
      date: _formatDateRange(),
      time: _startTime.format(context),
      host: _hostCtrl.text,
      place: _placeCtrl.text,
      feeMmk: 0,
      prizeLabel: _autoPrizeLabel(tiers),
      detail: _detailCtrl.text,
      agenda: '',
      imageUrl: _imageUrl,
      isBillboard: widget.isBillboard,
      entryPoints: entryPoints,
      participationMode: _participationMode,
      prizeTiers: tiers,
    );
    if (!msg.toLowerCase().contains('sent') &&
        !msg.toLowerCase().contains('published')) {
      if (mounted) {
        setState(() {
          _busy = false;
          _err = msg;
        });
      }
      return;
    }
    if (!mounted) return;
    Navigator.pop(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final tiers = _collectPrizeTiers();
    final prizeSummary = _autoPrizeLabel(tiers);
    return YuniArtPageScaffold(
      scene: YuniArtScene.requestEvent,
      title: 'Request an event',
      subtitle: 'Submit for High Privilege approval',
      child: Form(
        key: _formKey,
        autovalidateMode: _tried
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'High Privilege must approve before it appears to all students.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            if (_err != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Text(
                  _err!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            GearPhotoPicker(
              store: widget.store,
              initialUrl: _imageUrl,
              label: 'Event cover photo',
              aspectRatio: 16 / 9,
              pixelHint: '1200 × 675 px (16:9)',
              onUploaded: (u) => setState(() => _imageUrl = u),
            ),
            const SizedBox(height: 12),
            _field(
              _titleCtrl,
              'Event title *',
              'e.g. AI Hackathon',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _DatePickTile(
                    label: 'Start date *',
                    value: _startDate == null
                        ? 'Tap calendar'
                        : YuniCalendarPicker.formatShort(_startDate!),
                    accent: const Color(0xFFA78BFA),
                    onTap: _pickStartDate,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DatePickTile(
                    label: 'End date',
                    value: _endDate == null
                        ? 'Same day / Tap'
                        : YuniCalendarPicker.formatShort(_endDate!),
                    accent: const Color(0xFFF472B6),
                    onTap: _pickEndDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _DatePickTile(
                    label: 'Start time',
                    value: _startTime.format(context),
                    icon: Icons.schedule_rounded,
                    accent: const Color(0xFF38BDF8),
                    onTap: _pickTime,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    _placeCtrl,
                    'Place *',
                    'e.g. MIIT Hall',
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'Esports',
                      'Coding',
                      'Robotics',
                      'Hardware',
                      'Design',
                      'Tech Talk',
                      'Sports',
                      'Music & Culture',
                    ]
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) _selectedType = v;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCampus,
                    decoration: const InputDecoration(
                      labelText: 'Scope',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'Open to all universities',
                      'MIIT',
                      'UCSY',
                      'UTYCC',
                      'YTU',
                      'YU',
                      'MTU',
                      'UCSM',
                      'NMU',
                      'UM1',
                      'UM2',
                      'Other Uni',
                    ]
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) _selectedCampus = v;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _field(_hostCtrl, 'Host club', 'e.g. MIIT Robotics'),
            const SizedBox(height: 14),

            _sectionLabel('Prize options'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in const ['1st Only', '1 to 3', '1–3 & 4–10', 'Custom'])
                  ChoiceChip(
                    label: Text(p),
                    selected: _prizePreset == p,
                    onSelected: (_) => setState(() => _applyPrizePreset(p)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ..._tiers.asMap().entries.map((entry) {
              final i = entry.key;
              final tier = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: TextFormField(
                        controller: tier.rankCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Rank',
                          hintText: 'e.g. 1st Place',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: TextFormField(
                        controller: tier.rewardCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Reward',
                          hintText: 'e.g. 500 PTS',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                    ),
                    if (_prizePreset == 'Custom') ...[
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: _tiers.length <= 1
                            ? null
                            : () => setState(() {
                                  tier.dispose();
                                  _tiers.removeAt(i);
                                }),
                        icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFDC2626)),
                        tooltip: 'Remove tier',
                      ),
                    ],
                  ],
                ),
              );
            }),
            if (_prizePreset == 'Custom')
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    _tiers.add(_PrizeTierRow(rank: '', reward: ''));
                  }),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add tier'),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_outlined, size: 18, color: Color(0xFFB45309)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Prize summary: $prizeSummary',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            _sectionLabel('Entry mode'),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'free', label: Text('Free'), icon: Icon(Icons.lock_open_rounded)),
                ButtonSegment(value: 'points', label: Text('Points Entry'), icon: Icon(Icons.stars_rounded)),
              ],
              selected: {_entryMode},
              onSelectionChanged: (s) => setState(() => _entryMode = s.first),
            ),
            if (_entryMode == 'points') ...[
              const SizedBox(height: 10),
              _field(
                _entryPointsCtrl,
                'Entry points *',
                'e.g. 20',
                validator: (v) {
                  if (_entryMode != 'points') return null;
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n <= 0) return 'Enter points > 0';
                  return null;
                },
              ),
            ],

            const SizedBox(height: 14),
            _sectionLabel('Participation mode'),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'individual', label: Text('Individual'), icon: Icon(Icons.person_rounded)),
                ButtonSegment(value: 'team', label: Text('Team'), icon: Icon(Icons.groups_rounded)),
              ],
              selected: {_participationMode},
              onSelectionChanged: (s) => setState(() => _participationMode = s.first),
            ),
            const SizedBox(height: 6),
            Text(
              _participationMode == 'team'
                  ? 'Students register as a team. The registered list will show team names.'
                  : 'Students register individually. The registered list will show participants.',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),

            const SizedBox(height: 14),
            _field(
              _detailCtrl,
              'Description',
              'What will students do?',
              maxLines: 2,
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit for approval'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: Color(0xFF0F172A),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
    );
  }
}

class EventDetailPage extends StatefulWidget {
  const EventDetailPage({
    super.key,
    required this.store,
    required this.event,
  });

  final YuniStore store;
  final CampusEvent event;

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  bool _busy = false;
  bool _loadingRegs = true;

  @override
  void initState() {
    super.initState();
    _loadRegistrations();
  }

  Future<void> _loadRegistrations() async {
    await widget.store.fetchEventRegistrations(widget.event.id);
    if (mounted) {
      setState(() => _loadingRegs = false);
    }
  }

  Future<void> _handleRegister() async {
    if (_busy) return;
    final store = widget.store;
    final event = widget.event;
    String? teamId;
    String? teamName;

    if (event.participationMode == 'team') {
      final myTeams = store.myGroupTeams;
      if (myTeams.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You need to create or join a team in the Teams tab first.',
            ),
          ),
        );
        return;
      }
      final picked = await showModalBottomSheet<TeamOpening>(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Team to Register',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Choose which of your teams will join this event.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                ...myTeams.map(
                  (t) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFEEF2FF),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                    title: Text(
                      t.teamName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${t.memberCount} members · ${t.campusLabel}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pop(ctx, t),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (picked == null) return;
      teamId = picked.id;
      teamName = picked.teamName;
    }

    setState(() => _busy = true);
    final msg = await store.registerEvent(
      event.id,
      teamId: teamId,
      teamName: teamName,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final event = widget.event;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final registered = store.registeredEventIds.contains(event.id);
        final regs = store.registrationsFor(event.id);
        final isTeamMode = event.participationMode == 'team';
        final entryText = event.entryPoints > 0
            ? '${event.entryPoints} PTS'
            : (event.feeMmk == 0 ? 'Free' : '${event.feeMmk} MMK');
        return Scaffold(
          backgroundColor: const Color(0xFFF6F7FB),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Text(
              'Event Details',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              if (event.imageUrl != null && event.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      event.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: const Color(0xFFEEF2FF),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.event_rounded,
                          size: 40,
                          color: Color(0xFF4F46E5),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _detailPill(event.type, const Color(0xFF4F46E5)),
                        _detailPill(event.campus, const Color(0xFF0F766E)),
                        _detailPill(
                          isTeamMode ? 'Team Event' : 'Individual',
                          const Color(0xFF7C3AED),
                        ),
                        if (event.host.isNotEmpty)
                          _detailPill(event.host, const Color(0xFF64748B)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _detailRow(Icons.location_on_outlined, 'Where', event.place),
                    _detailRow(Icons.calendar_today_rounded, 'Date', event.date),
                    _detailRow(Icons.schedule_rounded, 'Time', event.time),
                    _detailRow(
                      Icons.confirmation_number_outlined,
                      'Entry',
                      entryText,
                    ),
                    _detailRow(
                      Icons.emoji_events_outlined,
                      'Award',
                      event.prizeLabel,
                    ),
                    if (event.prizeTiers.isNotEmpty) ...[
                      const Divider(height: 24),
                      const Text(
                        'Prize Breakdown',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...event.prizeTiers.map(
                        (tier) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  tier['rank'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  tier['reward'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (event.detail.isNotEmpty || event.agenda.isNotEmpty) ...[
                      const Divider(height: 24),
                      const Text(
                        'Schedule & Details',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (event.detail.isNotEmpty)
                        Text(
                          event.detail,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF475569),
                            height: 1.45,
                          ),
                        ),
                      if (event.agenda.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          event.agenda,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (registered)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Your Event Pass',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Color(0xFF166534),
                        ),
                      ),
                      const SizedBox(height: 10),
                      QrImageView(
                        data: store.ticketCodeFor(event.id),
                        size: 160,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ticket: ${store.ticketCodeFor(event.id)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: (registered || _busy) ? null : _handleRegister,
                style: FilledButton.styleFrom(
                  backgroundColor: registered
                      ? const Color(0xFF10B981)
                      : const Color(0xFF4F46E5),
                  disabledBackgroundColor: const Color(0xFFD1FAE5),
                  disabledForegroundColor: const Color(0xFF065F46),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        registered
                            ? Icons.verified_rounded
                            : Icons.check_circle_outline_rounded,
                      ),
                label: Text(
                  registered
                      ? 'Registered ✓'
                      : (isTeamMode
                          ? 'Register Team ($entryText)'
                          : 'Register ($entryText)'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isTeamMode
                              ? Icons.groups_rounded
                              : Icons.people_alt_rounded,
                          size: 18,
                          color: const Color(0xFF4F46E5),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isTeamMode
                              ? 'Registered Teams (${regs.length})'
                              : 'Registered Participants (${regs.length})',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_loadingRegs && regs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    else if (regs.isEmpty)
                      const Text(
                        'No registrations yet. Be the first to join!',
                        style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                      )
                    else
                      ...regs.asMap().entries.map((entry) {
                        final idx = entry.key + 1;
                        final reg = entry.value;
                        final label = isTeamMode
                            ? (reg.teamName?.isNotEmpty == true
                                ? reg.teamName!
                                : 'Team')
                            : (reg.studentUsername.isNotEmpty
                                ? '@${reg.studentUsername}'
                                : reg.studentName);
                        final sub = isTeamMode
                            ? 'Registered by ${reg.studentUsername.isNotEmpty ? "@${reg.studentUsername}" : reg.studentName}'
                            : reg.studentName;
                        final canOpenTeam =
                            isTeamMode && (reg.teamId?.isNotEmpty ?? false);
                        final prof =
                            isTeamMode ? null : store.profileFor(reg.studentId);
                        final canOpenProfile = !isTeamMode && prof != null;

                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 15,
                            backgroundColor: const Color(0xFFEEF2FF),
                            child: Text(
                              '#$idx',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                          ),
                          title: Text(
                            label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: Text(
                            sub,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          trailing: (canOpenTeam || canOpenProfile)
                              ? const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: Color(0xFF64748B),
                                )
                              : null,
                          onTap: canOpenTeam
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TeamDetailPage(
                                        store: store,
                                        teamId: reg.teamId!,
                                      ),
                                    ),
                                  );
                                }
                              : canOpenProfile
                                  ? () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => ViewProfileScreen(
                                            store: store,
                                            profile: prof,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: const Color(0xFF64748B)),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickTile extends StatelessWidget {
  const _DatePickTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
    this.icon = Icons.calendar_month_rounded,
  });

  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
