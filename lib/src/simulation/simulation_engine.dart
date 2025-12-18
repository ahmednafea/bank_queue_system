import 'dart:math';
import '../models/customer.dart';
import '../models/teller.dart';
import '../models/queue.dart';
import '../models/statistics.dart';

class SimulationEngine {
  static const int defaultNumTellers = 3;
  static const double defaultArrivalRate = 1.2;
  static const double defaultServiceRate = 1.0;
  
  final Random _random = Random();
  final List<Teller> _tellers = [];
  final List<QueueModel> _queues = [];
  final SimulationStatistics _statistics = SimulationStatistics();
  
  late DateTime _simulationStart;
  late DateTime _simulationEnd;
  late DateTime _currentTime;
  
  int _customerIdCounter = 1;
  bool _isSingleQueueMode = true;
  

  final int numTellers;
  final double arrivalRate;
  final double serviceRate;
  final int? maxQueueLengthPerQueue;
  final Duration simulationDuration;
  
  SimulationEngine({
    this.numTellers = defaultNumTellers,
    this.arrivalRate = defaultArrivalRate,
    this.serviceRate = defaultServiceRate,
    this.maxQueueLengthPerQueue,
    Duration? duration,
  }) : simulationDuration = duration ?? const Duration(minutes: 30) {

    for (int i = 1; i <= numTellers; i++) {
      _tellers.add(Teller(id: i));
    }
  }
  

  void setMode(bool isSingleQueue) {
    _isSingleQueueMode = isSingleQueue;
    _initializeQueues();
  }
  

  void _initializeQueues() {
    _queues.clear();
    
    if (_isSingleQueueMode) {

      _queues.add(QueueModel(id: 1));
    } else {

      for (int i = 1; i <= numTellers; i++) {
        _queues.add(QueueModel(id: i));
      }
    }
  }
  

  double _generateInterArrivalTime() {


    return -log(_random.nextDouble()) / arrivalRate;
  }
  

  double _generateServiceTime() {


    return -log(_random.nextDouble()) / serviceRate;
  }
  

  QueueModel _getQueueForCustomer() {
    if (_isSingleQueueMode) {

      return _queues[0];
    } else {

      QueueModel shortestQueue = _queues[0];
      for (var queue in _queues) {
        if (queue.length < shortestQueue.length) {
          shortestQueue = queue;
        }
      }
      return shortestQueue;
    }
  }
  

  QueueModel _getQueueForTeller(Teller teller) {
    if (_isSingleQueueMode) {

      return _queues[0];
    } else {

      return _queues[teller.id - 1];
    }
  }
  

  void _processArrivals() {

    double interArrivalTimeMinutes = _generateInterArrivalTime();
    double interArrivalSeconds = interArrivalTimeMinutes * 60.0;
    DateTime nextArrivalTime = _currentTime.add(
      Duration(seconds: interArrivalSeconds.round()),
    );
    

    if (!nextArrivalTime.isAfter(_simulationEnd)) {
      Customer customer = Customer(
        id: _customerIdCounter++,
        arrivalTime: nextArrivalTime,
      );
      

      QueueModel queue = _getQueueForCustomer();
      
      if (maxQueueLengthPerQueue != null &&
          queue.length >= maxQueueLengthPerQueue!) {

        _statistics.totalCustomersArrived++;
        _statistics.totalCustomersRejected++;
      } else {
        queue.enqueue(customer);
        _statistics.totalCustomersArrived++;
        _statistics.updateQueueLength(queue.length);
      }
      

      _currentTime = nextArrivalTime;
    } else {

      _currentTime = _simulationEnd;
    }
  }
  

  void _processServices() {
    for (var teller in _tellers) {
      if (teller.shouldCompleteService(_currentTime)) {
        Customer servedCustomer = teller.currentCustomer!;
        teller.completeService(_currentTime);
        _statistics.addServedCustomer(servedCustomer);
      }
    }

    for (var teller in _tellers) {
      if (!teller.isBusy) {
        QueueModel queue = _getQueueForTeller(teller);
        Customer? nextCustomer = queue.dequeue();
        if (nextCustomer != null) {
          double serviceTime = _generateServiceTime();
          teller.assignCustomer(nextCustomer, serviceTime, _currentTime);
        }
      }
    }
  }
  
  void run() {
    _initializeQueues();
    _statistics.reset();
    _customerIdCounter = 1;
    _simulationStart = DateTime.now();
    _simulationEnd = _simulationStart.add(simulationDuration);
    _currentTime = _simulationStart;

    while (_currentTime.isBefore(_simulationEnd)) {
      _processArrivals();
      _processServices();
      for (var queue in _queues) {
        _statistics.updateQueueLength(queue.length);
      }
    }

    bool hasActiveServices = true;
    while (hasActiveServices) {
      hasActiveServices = false;
      _currentTime = _currentTime.add(const Duration(seconds: 1));
      for (var teller in _tellers) {
        if (teller.shouldCompleteService(_currentTime)) {
          Customer servedCustomer = teller.currentCustomer!;
          teller.completeService(_currentTime);
          _statistics.addServedCustomer(servedCustomer);
          hasActiveServices = true;
        }
      }
    }
  }
  
  SimulationResults get results {
    return SimulationResults(
      isSingleQueue: _isSingleQueueMode,
      numTellers: numTellers,
      arrivalRate: arrivalRate,
      serviceRate: serviceRate,
      simulationDuration: simulationDuration,
      statistics: _statistics,
      tellers: _tellers,
      queues: _queues,
    );
  }
}

class SimulationResults {
  final bool isSingleQueue;
  final int numTellers;
  final double arrivalRate;
  final double serviceRate;
  final Duration simulationDuration;
  final SimulationStatistics statistics;
  final List<Teller> tellers;
  final List<QueueModel> queues;
  
  SimulationResults({
    required this.isSingleQueue,
    required this.numTellers,
    required this.arrivalRate,
    required this.serviceRate,
    required this.simulationDuration,
    required this.statistics,
    required this.tellers,
    required this.queues,
  });
  

  double get tellerUtilization {
    if (tellers.isEmpty) return 0.0;

    final double totalSeconds = simulationDuration.inSeconds.toDouble();
    if (totalSeconds <= 0) return 0.0;

    double sumServiceTime = 0.0;
    for (final teller in tellers) {
      sumServiceTime += teller.totalServiceTime;
    }

    return (sumServiceTime / (tellers.length * totalSeconds)) * 100.0;
  }
  
  @override
  String toString() {
    String mode = isSingleQueue ? "Single Queue" : "Multiple Queues";
    return '$mode Results: ${statistics.toString()}, Utilization: ${tellerUtilization.toStringAsFixed(2)}%';
  }
}