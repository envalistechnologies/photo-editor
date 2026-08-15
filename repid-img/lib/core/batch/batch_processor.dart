import 'dart:async';
import 'package:flutter/foundation.dart';
import 'batch_item.dart';

typedef ItemProcessor<TResult> =
    Future<TResult> Function(
      BatchItem<TResult> item,
      void Function(double progress) onProgress,
    );

class BatchProcessor<TResult> extends ChangeNotifier {
  final List<BatchItem<TResult>> _items;
  final ItemProcessor<TResult> _processor;

  bool _isProcessing = false;
  bool _isCancelled = false;
  int _currentIndex = -1;

  // ignore: prefer_initializing_formals
  BatchProcessor({
    required List<BatchItem<TResult>> items,
    required ItemProcessor<TResult> processor,
  }) : _items = items,
       _processor = processor;

  List<BatchItem<TResult>> get items => _items;
  bool get isProcessing => _isProcessing;
  bool get isCancelled => _isCancelled;
  int get currentIndex => _currentIndex;

  double get overallProgress {
    if (_items.isEmpty) return 0.0;
    double total = 0.0;
    for (var item in _items) {
      if (item.status == BatchItemStatus.completed ||
          item.status == BatchItemStatus.failed ||
          item.status == BatchItemStatus.skipped) {
        total += 1.0;
      } else if (item.status == BatchItemStatus.processing) {
        total += item.progress;
      }
    }
    return total / _items.length;
  }

  int get completedCount =>
      _items.where((i) => i.status == BatchItemStatus.completed).length;
  int get failedCount =>
      _items.where((i) => i.status == BatchItemStatus.failed).length;
  int get cancelledCount =>
      _items.where((i) => i.status == BatchItemStatus.cancelled).length;

  Future<void> start() async {
    if (_isProcessing) return;
    _isProcessing = true;
    _isCancelled = false;
    notifyListeners();

    for (int i = 0; i < _items.length; i++) {
      if (_isCancelled) break;

      final item = _items[i];
      if (item.status == BatchItemStatus.completed)
        continue; // Skip already completed if retrying

      _currentIndex = i;
      item.status = BatchItemStatus.processing;
      item.progress = 0.0;
      item.error = null;
      notifyListeners();

      try {
        final result = await _processor(item, (progress) {
          if (!_isCancelled) {
            item.progress = progress;
            notifyListeners();
          }
        });

        if (!_isCancelled) {
          item.result = result;
          item.status = BatchItemStatus.completed;
          item.progress = 1.0;
        } else {
          item.status = BatchItemStatus.cancelled;
        }
      } catch (e) {
        item.status = BatchItemStatus.failed;
        item.error = e.toString();
      }

      notifyListeners();
    }

    // Mark remaining items as cancelled if we cancelled mid-way
    if (_isCancelled) {
      for (int i = _currentIndex + 1; i < _items.length; i++) {
        if (_items[i].status == BatchItemStatus.queued) {
          _items[i].status = BatchItemStatus.cancelled;
        }
      }
    }

    _isProcessing = false;
    _currentIndex = -1;
    notifyListeners();
  }

  void cancel() {
    _isCancelled = true;
    notifyListeners();
  }
}
