import 'dart:collection';
import 'customer.dart';

class QueueModel {
  final int id;
  final Queue<Customer> _customers = Queue<Customer>();
  int maxLength = 0;

  QueueModel({required this.id});


  void enqueue(Customer customer) {
    _customers.add(customer);
    if (_customers.length > maxLength) {
      maxLength = _customers.length;
    }
  }


  Customer? dequeue() {
    if (_customers.isEmpty) return null;
    return _customers.removeFirst();
  }


  Customer? get nextCustomer => _customers.isEmpty ? null : _customers.first;


  bool get isEmpty => _customers.isEmpty;


  int get length => _customers.length;


  List<Customer> get customers => _customers.toList();


  void reset() {
    _customers.clear();
    maxLength = 0;
  }

  @override
  String toString() {
    return 'Queue(id: $id, length: $length, maxLength: $maxLength)';
  }
}