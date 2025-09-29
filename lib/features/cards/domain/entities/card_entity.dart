class CardEntity {
  final String bankName;
  final String last4Digits;
  final DateTime billingCycleStart;
  final DateTime billingCycleEnd;       // End of credit cycle
  final DateTime paymentDueDate;// Payment due
  final String? user;

  CardEntity({
    required this.bankName,
    required this.last4Digits,
    required this.billingCycleStart,
    required this.billingCycleEnd,
    required this.paymentDueDate,
    this.user,
  });

  // Credit cycle start = previous month same day
  DateTime get creditCycleStart => billingCycleStart;

  // Credit cycle end = billingDate
  DateTime get creditCycleEnd => billingCycleEnd;

  // Max days = cycle days + days until payment due
  int get maxDays => creditCycleEnd.difference(creditCycleStart).inDays + paymentDueDate.difference(creditCycleEnd).inDays;

  // Days elapsed since cycle start
  int get elapsedDays => DateTime.now().difference(creditCycleStart).inDays.clamp(0, maxDays);

  // Progress for circular indicator
  double get progress => ((maxDays - elapsedDays) / maxDays).clamp(0.0, 1.0);

  // Days left to billing
  int get daysLeftToBilling => creditCycleEnd.difference(DateTime.now()).inDays;

  // Days left to payment
  int get daysLeftToPayment => paymentDueDate.difference(DateTime.now()).inDays;
}
