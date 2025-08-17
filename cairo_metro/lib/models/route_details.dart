class RouteDetails {
  final List<String> path;
  final int stops;
  final int timeMinutes;
  final String timeFormatted;
  final int cost;
  final String direction;
  final String? interchangeStation;

  const RouteDetails({
    required this.path,
    required this.stops,
    required this.timeMinutes,
    required this.timeFormatted,
    required this.cost,
    required this.direction,
    this.interchangeStation,
  });
}
