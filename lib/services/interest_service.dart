class InterestService {
  /// Simple Interest = (Principal × Rate × Time) / 100
  ///
  /// [principal]    — loan amount in ₹
  /// [annualRate]   — interest rate per year (e.g. 12 for 12%)
  /// [fromDate]     — when the loan started
  /// [toDate]       — calculate interest up to this date (defaults to today)
  static double calculateSimpleInterest({
    required double principal,
    required double annualRate,
    required DateTime fromDate,
    DateTime? toDate,
  }) {
    final endDate = toDate ?? DateTime.now();

    // Calculate time in years as a decimal (e.g. 6 months = 0.5 years)
    final days = endDate.difference(fromDate).inDays;
    final timeInYears = days / 365.0;

    // SI formula
    final interest = (principal * annualRate * timeInYears) / 100;
    return interest < 0 ? 0 : interest; // never return negative
  }

  /// Total amount due = Principal + Interest
  static double totalAmountDue({
    required double principal,
    required double annualRate,
    required DateTime fromDate,
    DateTime? toDate,
  }) {
    return principal +
        calculateSimpleInterest(
          principal: principal,
          annualRate: annualRate,
          fromDate: fromDate,
          toDate: toDate,
        );
  }

  /// Monthly interest = Annual interest / 12
  static double monthlyInterest({
    required double principal,
    required double annualRate,
  }) {
    return (principal * annualRate) / (100 * 12);
  }
}