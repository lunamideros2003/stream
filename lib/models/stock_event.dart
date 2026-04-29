enum EventType { sell, restock, reset }

class StockEvent {
  final EventType type;
  final int stockAfter;
  final DateTime timestamp;

  StockEvent({
    required this.type,
    required this.stockAfter,
    required this.timestamp,
  });

  String get label {
    switch (type) {
      case EventType.sell:
        return 'Vendida 1 unidad';
      case EventType.restock:
        return 'Reabastecida 1 unidad';
      case EventType.reset:
        return 'Stock reiniciado';
    }
  }

  String get timeFormatted {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
