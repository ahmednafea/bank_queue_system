import 'customer.dart';

class Teller {
  final int id;
  bool isBusy = false;
  Customer? currentCustomer;
  DateTime? busyUntil;
  int customersServed = 0;
  double totalServiceTime = 0.0;
  
  Teller({required this.id});


  void assignCustomer(Customer customer, double serviceTimeMinutes, DateTime currentTime) {
    isBusy = true;
    currentCustomer = customer;
    customer.serviceStartTime = currentTime;

    final double serviceSeconds = serviceTimeMinutes * 60.0;
    busyUntil = currentTime.add(Duration(seconds: serviceSeconds.round()));
    totalServiceTime += serviceSeconds;
  }


  void completeService(DateTime currentTime) {
    if (currentCustomer != null) {
      currentCustomer!.departureTime = currentTime;
      customersServed++;
    }
    isBusy = false;
    currentCustomer = null;
    busyUntil = null;
  }


  bool shouldCompleteService(DateTime currentTime) {
    if (!isBusy || busyUntil == null) return false;
    return !currentTime.isBefore(busyUntil!);
  }


  double calculateUtilization(DateTime simulationStart, DateTime simulationEnd) {
    if (simulationStart.isAfter(simulationEnd)) return 0.0;
    
    final totalTime = simulationEnd.difference(simulationStart).inMilliseconds / 1000.0;
    if (totalTime <= 0) return 0.0;
    
    return (totalServiceTime / totalTime) * 100.0;
  }

  @override
  String toString() {
    return 'Teller(id: $id, busy: $isBusy, customersServed: $customersServed, utilization: ${calculateUtilization(DateTime.now(), DateTime.now()).toStringAsFixed(2)}%)';
  }
}