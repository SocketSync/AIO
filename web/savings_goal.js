// ============================================================
// FinWise: Savings Goal Progress (pure logic)
// Mirrors lib/models/savings_goal.dart (Dart) exactly for
// Flutter/HTML parity:
//   remainingAmount, completionPercentage, progressFraction,
//   isCompleted
// No UI, no network, no dependencies.
// ============================================================

/** Amount still needed to reach the target. Floored at 0 for overfunded goals. */
function remainingAmount(targetAmount, currentSavedAmount) {
  const safeCurrent = currentSavedAmount === null ? 0 : currentSavedAmount;
  if (!Number.isFinite(targetAmount) || !Number.isFinite(safeCurrent)) return 0;
  return Math.max(targetAmount - safeCurrent, 0);
}

/** Completion percentage, capped at 100 for overfunded goals. 0 when target <= 0 or non-finite. */
function completionPercentage(targetAmount, currentSavedAmount) {
  const safeCurrent = currentSavedAmount === null ? 0 : currentSavedAmount;
  if (!Number.isFinite(targetAmount) || targetAmount <= 0) return 0;
  if (!Number.isFinite(safeCurrent)) return 0;
  return Math.min(Math.max((safeCurrent / targetAmount) * 100, 0), 100);
}

/** Fractional progress (0.0 - 1.0) for use in a progress bar. */
function progressFraction(targetAmount, currentSavedAmount) {
  return completionPercentage(targetAmount, currentSavedAmount) / 100;
}

/** Derived completion flag. Never persisted. */
function isCompleted(targetAmount, currentSavedAmount) {
  const safeCurrent = currentSavedAmount === null ? 0 : currentSavedAmount;
  if (!Number.isFinite(targetAmount) || targetAmount < 0) return false;
  if (!Number.isFinite(safeCurrent)) return false;
  return safeCurrent >= targetAmount;
}

module.exports = {
  remainingAmount,
  completionPercentage,
  progressFraction,
  isCompleted,
};
