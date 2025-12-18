class Customer {
  final int id;
  final DateTime arrivalTime;
  DateTime? serviceStartTime;
  DateTime? departureTime;
  
  Customer({
    required this.id,
    required this.arrivalTime,
  });


  double get waitingTime {
    if (serviceStartTime == null) return 0;
    return serviceStartTime!.difference(arrivalTime).inMilliseconds / 1000.0;
  }


  double get totalTimeInSystem {
    if (departureTime == null) return 0;
    return departureTime!.difference(arrivalTime).inMilliseconds / 1000.0;
  }


  bool get hasDeparted => departureTime != null;

  @override
  String toString() {
    return 'Customer(id: $id, arrival: $arrivalTime, waiting: ${waitingTime.toStringAsFixed(2)}s, total: ${totalTimeInSystem.toStringAsFixed(2)}s)';
  }
}