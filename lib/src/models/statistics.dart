import 'customer.dart';

class SimulationStatistics {
  int totalCustomersArrived = 0;
  int totalCustomersServed = 0;
  int totalCustomersRejected = 0;
  double totalWaitingTime = 0.0;
  double totalSystemTime = 0.0;
  int maxQueueLength = 0;
  int minQueueLength = 0;
  List<double> waitingTimes = [];
  List<double> systemTimes = [];


  void addServedCustomer(Customer customer) {
    totalCustomersServed++;
    totalWaitingTime += customer.waitingTime;
    totalSystemTime += customer.totalTimeInSystem;
    waitingTimes.add(customer.waitingTime);
    systemTimes.add(customer.totalTimeInSystem);
  }


  void accumulateFrom(SimulationStatistics other) {
    totalCustomersArrived += other.totalCustomersArrived;
    totalCustomersServed += other.totalCustomersServed;
    totalCustomersRejected += other.totalCustomersRejected;
    totalWaitingTime += other.totalWaitingTime;
    totalSystemTime += other.totalSystemTime;
    maxQueueLength = maxQueueLength > other.maxQueueLength
        ? maxQueueLength
        : other.maxQueueLength;
    if (minQueueLength == 0) {
      minQueueLength = other.minQueueLength;
    } else if (other.minQueueLength != 0 &&
        other.minQueueLength < minQueueLength) {
      minQueueLength = other.minQueueLength;
    }
    waitingTimes.addAll(other.waitingTimes);
    systemTimes.addAll(other.systemTimes);
  }


  void updateQueueLength(int currentLength) {
    if (currentLength > maxQueueLength) {
      maxQueueLength = currentLength;
    }
    if (currentLength < minQueueLength || minQueueLength == 0) {
      minQueueLength = currentLength;
    }
  }


  double get averageWaitingTime {
    if (totalCustomersServed == 0) return 0.0;
    return totalWaitingTime / totalCustomersServed;
  }


  double get averageSystemTime {
    if (totalCustomersServed == 0) return 0.0;
    return totalSystemTime / totalCustomersServed;
  }




  void reset() {
    totalCustomersArrived = 0;
    totalCustomersServed = 0;
    totalCustomersRejected = 0;
    totalWaitingTime = 0.0;
    totalSystemTime = 0.0;
    maxQueueLength = 0;
    minQueueLength = 0;
    waitingTimes.clear();
    systemTimes.clear();
  }

  @override
  String toString() {
    return 'Statistics(customersServed: $totalCustomersServed, rejected: $totalCustomersRejected, avgWaiting: ${averageWaitingTime.toStringAsFixed(2)}s, avgSystem: ${averageSystemTime.toStringAsFixed(2)}s, maxQueue: $maxQueueLength)';
  }
}