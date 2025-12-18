import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'src/simulation/simulation_engine.dart';
import 'src/widgets/queue_visualization.dart';
import 'src/widgets/statistics_display.dart';
import 'src/widgets/chart_widget.dart';
import 'src/models/statistics.dart';

void main() {
  runApp(const BankQueueApp());
}

class BankQueueApp extends StatelessWidget {
  const BankQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bank Queue Management System',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        cardColor: Colors.white,
        useMaterial3: false,
      ),
      home: const BankQueueSimulationPage(),
    );
  }
}

class BankQueueSimulationPage extends StatefulWidget {
  const BankQueueSimulationPage({super.key});

  @override
  State<BankQueueSimulationPage> createState() =>
      _BankQueueSimulationPageState();
}

class _BankQueueSimulationPageState extends State<BankQueueSimulationPage> {
  final Random _random = Random();


  int minTellers = 2;
  int maxTellers = 4;
  int maxClientsPerQueue = 10;
  double arrivalRatePerMinute = 1.2;
  double averageServiceTimeMinutes = 1.0;


  final SimulationStatistics _singleAggregatedStats = SimulationStatistics();
  final SimulationStatistics _multipleAggregatedStats = SimulationStatistics();
  double bankDayMinutes = 480;
  double stepMinutes = 5;
  double _simulatedMinutes = 0;

  SimulationResults? singleQueueResults;
  SimulationResults? multipleQueuesResults;
  bool isSimulating = false;
  Timer? _simulationTimer;

  void _performSimulationStep() {
    final double effectiveBankDayMinutes = bankDayMinutes <= 0
        ? 480
        : bankDayMinutes;
    final double effectiveStepMinutes = stepMinutes <= 0 ? 5 : stepMinutes;

    if (_simulatedMinutes >= effectiveBankDayMinutes) {
      _simulationTimer?.cancel();
      setState(() {
        isSimulating = false;
      });
      return;
    }

    try {

      final int minT = minTellers <= 0 ? 1 : minTellers;
      final int maxT = maxTellers < minT ? minT : maxTellers;
      final int numTellers = maxT == minT
          ? minT
          : minT + _random.nextInt(maxT - minT + 1);

      final int maxQueue = maxClientsPerQueue <= 0
          ? 1000000
          : maxClientsPerQueue;

      final double effectiveArrivalRate = arrivalRatePerMinute <= 0
          ? SimulationEngine.defaultArrivalRate
          : arrivalRatePerMinute;

      final double effectiveAvgServiceMinutes = averageServiceTimeMinutes <= 0
          ? (1.0 / SimulationEngine.defaultServiceRate)
          : averageServiceTimeMinutes;
      final double serviceRatePerMinute = 1.0 / effectiveAvgServiceMinutes;


      final Duration stepDuration = Duration(
        minutes: effectiveStepMinutes.round(),
      );


      final singleQueueEngine = SimulationEngine(
        numTellers: numTellers,
        arrivalRate: effectiveArrivalRate,
        serviceRate: serviceRatePerMinute,
        maxQueueLengthPerQueue: maxQueue,
        duration: stepDuration,
      );

      final multipleQueuesEngine = SimulationEngine(
        numTellers: numTellers,
        arrivalRate: effectiveArrivalRate,
        serviceRate: serviceRatePerMinute,
        maxQueueLengthPerQueue: maxQueue,
        duration: stepDuration,
      );


      singleQueueEngine.setMode(true);
      singleQueueEngine.run();
      final singleResults = singleQueueEngine.results;


      multipleQueuesEngine.setMode(false);
      multipleQueuesEngine.run();
      final multipleResults = multipleQueuesEngine.results;

      setState(() {

        _singleAggregatedStats.accumulateFrom(singleResults.statistics);
        _multipleAggregatedStats.accumulateFrom(multipleResults.statistics);
        _simulatedMinutes += effectiveStepMinutes;

        singleQueueResults = singleResults;
        multipleQueuesResults = multipleResults;
      });


      if (_simulatedMinutes >= effectiveBankDayMinutes) {
        _simulationTimer?.cancel();
        setState(() {
          isSimulating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Simulation error: $e')));
      }
    }
  }

  Future<void> _runSimulation() async {

    _simulationTimer?.cancel();

    setState(() {

      isSimulating = true;
      _simulatedMinutes = 0;
      _singleAggregatedStats.reset();
      _multipleAggregatedStats.reset();
      singleQueueResults = null;
      multipleQueuesResults = null;
    });


    _performSimulationStep();


    _simulationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _performSimulationStep();
    });
  }

  void _stopSimulation() {
    _simulationTimer?.cancel();
    setState(() {
      isSimulating = false;
    });
  }

  void _resetSimulation() {
    _simulationTimer?.cancel();
    setState(() {
      isSimulating = false;
      _simulatedMinutes = 0;
      _singleAggregatedStats.reset();
      _multipleAggregatedStats.reset();
      singleQueueResults = null;
      multipleQueuesResults = null;
    });
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  Widget _buildHeaderMetricChip(String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(top: 24),
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).primaryColor,
                          Theme.of(context).primaryColor.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bank Queue Management System',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                       
                        if (_simulatedMinutes > 0 &&
                            singleQueueResults != null &&
                            multipleQueuesResults != null) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _buildHeaderMetricChip(
                                'Single queue served today',
                                _singleAggregatedStats.totalCustomersServed,
                              ),
                              _buildHeaderMetricChip(
                                'Multiple queues served today',
                                _multipleAggregatedStats.totalCustomersServed,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),


                  Card(
                    margin: const EdgeInsets.all(16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Simulation Controls',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Icon(
                                Icons.settings_applications,
                                color: Theme.of(context).primaryColor,
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          const Text(
                            'Compare single centralized queue vs multiple queues for bank tellers.',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Parameters (optional – defaults are used if left empty):',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: 180,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Min tellers',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: minTellers.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    final parsed = int.tryParse(value);
                                    if (parsed != null) {
                                      setState(() => minTellers = parsed);
                                    }
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 180,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Max tellers',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: maxTellers.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    final parsed = int.tryParse(value);
                                    if (parsed != null) {
                                      setState(() => maxTellers = parsed);
                                    }
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 220,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Max clients per queue',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: maxClientsPerQueue.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    final parsed = int.tryParse(value);
                                    if (parsed != null) {
                                      setState(
                                        () => maxClientsPerQueue = parsed,
                                      );
                                    }
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 220,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Avg arrivals per minute',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: arrivalRatePerMinute
                                      .toStringAsFixed(1),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (value) {
                                    final parsed = double.tryParse(value);
                                    if (parsed != null) {
                                      setState(
                                        () => arrivalRatePerMinute = parsed,
                                      );
                                    }
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 220,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Avg service time (min)',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: averageServiceTimeMinutes
                                      .toStringAsFixed(2),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (value) {
                                    final parsed = double.tryParse(value);
                                    if (parsed != null) {
                                      setState(
                                        () =>
                                            averageServiceTimeMinutes = parsed,
                                      );
                                    }
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 200,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Bank day length (min)',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: bankDayMinutes.toStringAsFixed(
                                    0,
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (value) {
                                    final parsed = double.tryParse(value);
                                    if (parsed != null) {
                                      setState(() => bankDayMinutes = parsed);
                                    }
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 200,
                                child: TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Step size (min per tick)',
                                    border: OutlineInputBorder(),
                                  ),
                                  initialValue: stepMinutes.toStringAsFixed(0),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (value) {
                                    final parsed = double.tryParse(value);
                                    if (parsed != null) {
                                      setState(() => stepMinutes = parsed);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isSimulating
                                      ? null
                                      : _runSimulation,
                                  icon: const Icon(Icons.play_arrow),
                                  label: Text(
                                    isSimulating
                                        ? 'Running Simulation...'
                                        : 'Run Simulation',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                    textStyle: const TextStyle(fontSize: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              OutlinedButton.icon(
                                onPressed: isSimulating
                                    ? _stopSimulation
                                    : null,
                                icon: const Icon(Icons.stop),
                                label: const Text('Stop'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: _resetSimulation,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Reset'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: _runSimulation,
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Restart'),
                              ),
                            ],
                          ),
                          if (isSimulating) ...[
                            const SizedBox(height: 20),
                            const Center(
                              child: Column(
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 12),
                                  Text('Running simulation, please wait...'),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),


                  if (singleQueueResults != null &&
                      multipleQueuesResults != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Simulation Overview (Bank Day Progress: '
                        '${_simulatedMinutes.toInt()} / ${bankDayMinutes.toInt()} minutes)',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                QueueVisualization(
                                  tellers: singleQueueResults!.tellers,
                                  queues: singleQueueResults!.queues,
                                  isSingleQueueMode: true,
                                  title: 'Single Queue System',
                                ),
                                StatisticsDisplay(
                                  statistics: _singleAggregatedStats,
                                  tellerUtilization:
                                      singleQueueResults!.tellerUtilization,
                                  title: 'Single Queue Statistics',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: [
                                QueueVisualization(
                                  tellers: multipleQueuesResults!.tellers,
                                  queues: multipleQueuesResults!.queues,
                                  isSingleQueueMode: false,
                                  title: 'Multiple Queues System',
                                ),
                                StatisticsDisplay(
                                  statistics: _multipleAggregatedStats,
                                  tellerUtilization:
                                      multipleQueuesResults!.tellerUtilization,
                                  title: 'Multiple Queues Statistics',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),


                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                      child: Text(
                        'Performance Comparison',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ComparisonChart(
                        singleQueueStats: singleQueueResults!.statistics,
                        multipleQueuesStats: multipleQueuesResults!.statistics,
                        singleQueueUtilization:
                            singleQueueResults!.tellerUtilization,
                        multipleQueuesUtilization:
                            multipleQueuesResults!.tellerUtilization,
                      ),
                    ),
                  ] else if (!isSimulating) ...[

                    Card(
                      margin: const EdgeInsets.all(16),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info,
                                  color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'About This Simulation',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            const Text(
                              'This application simulates a bank queuing system to compare two common approaches:',
                            ),
                            const SizedBox(height: 16),
                            ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.looks_one),
                              ),
                              title: const Text('Single Centralized Queue'),
                              subtitle: const Text(
                                'All customers wait in one line and are served by the next available teller.',
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                            ),
                            ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.looks_two),
                              ),
                              title: const Text('Multiple Queues'),
                              subtitle: const Text(
                                'Each teller has their own queue, and customers choose a queue to wait in.',
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Click "Run Simulation" to compare the performance of both systems.',
                                style: TextStyle(fontStyle: FontStyle.italic),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],


                 
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
