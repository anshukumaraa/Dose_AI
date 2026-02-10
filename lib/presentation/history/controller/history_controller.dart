class HistoryController {
  DateTime startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime endDate = DateTime.now();
  Map<String, dynamic>? statistics;
  bool isLoading = false;
  String? error;

  void setDateRange(DateTime start, DateTime end) {
    startDate = start;
    endDate = end;
  }

  void setStatistics(Map<String, dynamic>? stats) {
    statistics = stats;
  }

  void setLoading(bool loading) {
    isLoading = loading;
  }

  void setError(String? errorMessage) {
    error = errorMessage;
  }

  void reset() {
    startDate = DateTime.now().subtract(const Duration(days: 30));
    endDate = DateTime.now();
    statistics = null;
    isLoading = false;
    error = null;
  }
}