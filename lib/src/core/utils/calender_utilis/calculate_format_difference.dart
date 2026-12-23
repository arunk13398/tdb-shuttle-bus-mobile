int calculateAndFormatDifference(DateTime start, DateTime end) {
  Duration duration = end.difference(start);
  // Format the Duration into minutes
  int totalMinutes = duration.inMinutes;
  return totalMinutes;
}
