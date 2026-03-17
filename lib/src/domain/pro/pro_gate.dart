class ProGate {
  const ProGate({required this.isPro});

  final bool isPro;

  bool canCreateNewPlan({required int existingPlanCount}) {
    if (isPro) return true;
    return existingPlanCount < 1;
  }

  bool canExportHdReport() => isPro;

  bool canUseAdvancedReminders() => isPro;
}
