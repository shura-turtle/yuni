import 'package:flutter/material.dart';

/// Pastel rounded calendar date picker dialog inspired by modern clean card
/// calendars, allowing users to tap a day instead of typing dates manually.
class YuniCalendarPicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime? firstDate;
  final String title;
  final Color accentColor;

  const YuniCalendarPicker({
    super.key,
    required this.initialDate,
    this.firstDate,
    this.title = 'Select date',
    this.accentColor = const Color(0xFFA78BFA),
  });

  static Future<DateTime?> pick(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    String title = 'Select date',
    Color accentColor = const Color(0xFFA78BFA),
  }) {
    final now = DateTime.now();
    return showDialog<DateTime>(
      context: context,
      barrierColor: Colors.black45,
      builder: (_) => YuniCalendarPicker(
        initialDate: initialDate ?? now,
        firstDate: firstDate,
        title: title,
        accentColor: accentColor,
      ),
    );
  }

  static String formatShort(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  State<YuniCalendarPicker> createState() => _YuniCalendarPickerState();
}

class _YuniCalendarPickerState extends State<YuniCalendarPicker> {
  late DateTime _month;
  late DateTime _selected;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    _selected = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _month = DateTime(_selected.year, _selected.month, 1);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final firstWeekday = _month.weekday; // 1 = Mon ... 7 = Sun
    final leadingEmpty = firstWeekday - 1;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;
    final minDate = widget.firstDate == null
        ? null
        : DateTime(
            widget.firstDate!.year,
            widget.firstDate!.month,
            widget.firstDate!.day,
          );

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 19),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '${_monthNames[_month.month - 1]} ${_month.year}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                _WeekdayLabel('M'),
                _WeekdayLabel('T'),
                _WeekdayLabel('W'),
                _WeekdayLabel('T'),
                _WeekdayLabel('F'),
                _WeekdayLabel('S'),
                _WeekdayLabel('S', isSunday: true),
              ],
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (_, idx) {
                final dayNum = idx - leadingEmpty + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final date = DateTime(_month.year, _month.month, dayNum);
                final disabled = minDate != null && date.isBefore(minDate);
                final isSelected = date.year == _selected.year &&
                    date.month == _selected.month &&
                    date.day == _selected.day;
                final isSunday = date.weekday == DateTime.sunday;

                return GestureDetector(
                  onTap: disabled
                      ? null
                      : () {
                          setState(() => _selected = date);
                          Navigator.pop(context, date);
                        },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? widget.accentColor
                          : Colors.transparent,
                    ),
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: disabled
                            ? const Color(0xFFCBD5E1)
                            : isSelected
                                ? Colors.white
                                : isSunday
                                    ? const Color(0xFFEC4899)
                                    : const Color(0xFF334155),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String text;
  final bool isSunday;

  const _WeekdayLabel(this.text, {this.isSunday = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isSunday ? const Color(0xFFEC4899) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
