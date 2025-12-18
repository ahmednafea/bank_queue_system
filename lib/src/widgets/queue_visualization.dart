import 'package:flutter/material.dart';
import '../models/teller.dart';
import '../models/queue.dart';

class QueueVisualization extends StatelessWidget {
  final List<Teller> tellers;
  final List<QueueModel> queues;
  final bool isSingleQueueMode;
  final String title;

  const QueueVisualization({
    super.key,
    required this.tellers,
    required this.queues,
    required this.isSingleQueueMode,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSingleQueueMode
                        ? Colors.blue[100]
                        : Colors.orange[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isSingleQueueMode ? 'Single Queue' : 'Multiple Queues',
                    style: TextStyle(
                      color: isSingleQueueMode
                          ? Colors.blue[800]
                          : Colors.orange[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isSingleQueueMode)
              _buildSingleQueueView(context)
            else
              _buildMultipleQueuesView(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleQueueView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.account_balance, color: Colors.blue),
              SizedBox(width: 12),
              Text(
                'Centralized Queue System',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildQueueDisplay(queues.isNotEmpty ? queues[0] : null, context),
        const SizedBox(height: 24),
        const Text(
          'Bank Tellers',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 12),
        _buildTellersGrid(context),
      ],
    );
  }

  Widget _buildMultipleQueuesView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.account_tree, color: Colors.orange),
              SizedBox(width: 12),
              Text(
                'Multiple Queues System',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildTellersWithQueues(context),
      ],
    );
  }

  Widget _buildQueueDisplay(QueueModel? queue, BuildContext context) {
    if (queue == null) {
      return const Center(child: Text('No queue data'));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[50]!, Colors.blue[100]!],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.people, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Customer Queue',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQueueStat(
                'Current',
                queue.length.toString(),
                Icons.hourglass_bottom,
              ),
              _buildQueueStat(
                'Maximum',
                queue.maxLength.toString(),
                Icons.show_chart,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: queue.length > 0
                ? (queue.length / (queue.maxLength > 0 ? queue.maxLength : 10))
                      .clamp(0.0, 1.0)
                : 0.0,
            backgroundColor: Colors.blue[100],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildTellersGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 600;
        final int crossAxisCount = isWide ? 4 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.2,
          ),
          itemCount: tellers.length,
          itemBuilder: (context, index) =>
              _buildTellerCard(tellers[index], context),
        );
      },
    );
  }

  Widget _buildTellersWithQueues(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 800;
        final double itemWidth = isWide
            ? (constraints.maxWidth - 24) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(tellers.length, (index) {
            final queue = queues.isNotEmpty && index < queues.length
                ? queues[index]
                : null;
            return SizedBox(
              width: itemWidth,
              child: _buildTellerWithQueue(tellers[index], queue, context),
            );
          }),
        );
      },
    );
  }

  Widget _buildTellerWithQueue(
    Teller teller,
    QueueModel? queue,
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTellerCard(teller, context),
          const SizedBox(height: 8),
          if (queue != null) _buildMiniQueueDisplay(queue),
        ],
      ),
    );
  }

  Widget _buildMiniQueueDisplay(QueueModel queue) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.orange),
              SizedBox(width: 4),
              Text('Queue:', style: TextStyle(fontSize: 12)),
            ],
          ),
          Text(
            '${queue.length} waiting',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            'Max: ${queue.maxLength}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTellerCard(Teller teller, BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: teller.isBusy ? Colors.green[100] : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                teller.isBusy ? Icons.work : Icons.work_outline,
                color: teller.isBusy ? Colors.green : Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Teller ${teller.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: teller.isBusy ? Colors.green[100] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                teller.isBusy ? 'BUSY' : 'IDLE',
                style: TextStyle(
                  color: teller.isBusy ? Colors.green[800] : Colors.grey[800],
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
            if (teller.currentCustomer != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Serving C${teller.currentCustomer!.id}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
