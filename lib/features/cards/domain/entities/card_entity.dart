class CardEntity {
  final String bankName;
  final int last4Digits;

  /// Rule: cycle starts every month on this day
  final int cycleStartDay;

  /// Rule: payment is always due on this day of month
  final int dueDay;

  final String? user;

  CardEntity({required this.bankName, required this.last4Digits, required this.cycleStartDay, required this.dueDay, this.user});

  DateTime get _today => DateTime.now();

  /// Current cycle start
  DateTime get creditCycleStart {
    DateTime start = DateTime(_today.year, _today.month, cycleStartDay);

    if (_today.day < cycleStartDay) {
      start = DateTime(_today.year, _today.month - 1, cycleStartDay);
    }

    return start;
  }

  /// Current cycle end
  DateTime get creditCycleEnd {
    DateTime nextStart = DateTime(creditCycleStart.year, creditCycleStart.month + 1, cycleStartDay);

    return nextStart.subtract(const Duration(days: 1));
  }

  /// Current due date
  DateTime get paymentDueDate {
    DateTime cycleEnd = creditCycleEnd;

    /// If dueDay > cycleEnd.day, due is in the SAME month
    if (dueDay > cycleEnd.day) {
      return DateTime(cycleEnd.year, cycleEnd.month, dueDay);
    } else {
      /// Otherwise, due is in the NEXT month
      return DateTime(cycleEnd.year, cycleEnd.month + 1, dueDay);
    }
  }

  /// Total days from cycle start to due date
  int get maxDays => paymentDueDate.difference(creditCycleStart).inDays;

  /// Days elapsed since cycle start
  int get elapsedDays => _today.difference(creditCycleStart).inDays.clamp(0, maxDays);

  /// Progress for circular indicator
  double get progress => ((maxDays - elapsedDays) / maxDays).clamp(0.0, 1.0);

  /// Days left to billing
  int get daysLeftToBilling => creditCycleEnd.difference(_today).inDays;

  /// Days left to payment
  int get daysLeftToPayment => paymentDueDate.difference(_today).inDays;
}
