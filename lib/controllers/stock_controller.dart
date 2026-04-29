import 'dart:async';
import '../models/product.dart';
import '../models/stock_event.dart';

class StockController {
  static const int maxStock = 20;

  final List<Product> products = [
    Product(
      name: 'Laptop Pro X',
      category: 'Electrónica',
      sku: 'SKU: LP-2024-X',
      price: 1299.99,
      stock: maxStock,
      imageUrls: [
        'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?auto=format&fit=crop&w=600&q=80',
      ],
    ),
    Product(
      name: 'iPhone 15 Pro',
      category: 'Electrónica',
      sku: 'SKU: IP-2024-15',
      price: 999.99,
      stock: maxStock,
      imageUrls: [
        'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1565849904461-04a58ad377e0?auto=format&fit=crop&w=600&q=80',
      ],
    ),
    Product(
      name: 'Sony WH-1000XM5',
      category: 'Electrónica',
      sku: 'SKU: SW-2024-5',
      price: 349.99,
      stock: maxStock,
      imageUrls: [
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1484704849700-f032a568e944?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1583394293318-1a8e1a6f7936?auto=format&fit=crop&w=600&q=80',
      ],
    ),
    Product(
      name: 'iPad Pro M4',
      category: 'Electrónica',
      sku: 'SKU: IPD-2024-M4',
      price: 1099.99,
      stock: maxStock,
      imageUrls: [
        'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1561154464-82e9adf32764?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1589739900243-4b52cd9b104e?auto=format&fit=crop&w=600&q=80',
      ],
    ),
    Product(
      name: 'Apple Watch Ultra',
      category: 'Electrónica',
      sku: 'SKU: AW-2024-U',
      price: 799.99,
      stock: maxStock,
      imageUrls: [
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1579586337278-3befd40fd17a?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1546868871-7041f2a55e12?auto=format&fit=crop&w=600&q=80',
      ],
    ),
    Product(
      name: 'Sony Alpha A7 IV',
      category: 'Electrónica',
      sku: 'SKU: SA-2024-A7',
      price: 2499.99,
      stock: maxStock,
      imageUrls: [
        'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1502920917128-1aa500764b76?auto=format&fit=crop&w=600&q=80',
        'https://images.unsplash.com/photo-1452780212132-6f34f4d1e5a4?auto=format&fit=crop&w=600&q=80',
      ],
    ),
  ];

  int selectedIndex = 0;

  final StreamController<Product> _streamController =
      StreamController<Product>.broadcast();

  final List<StockEvent> recentEvents = [];

  Stream<Product> get stockStream => _streamController.stream;
  Product get currentProduct => products[selectedIndex];

  void selectProduct(int index) {
    selectedIndex = index;
    recentEvents.clear();
    _streamController.add(currentProduct);
  }

  void sell() {
    final p = currentProduct;
    if (p.stock > 0) {
      p.stock--;
      p.totalSold++;
      _recordEvent(EventType.sell);
      _streamController.add(p);
    }
  }

  void restock() {
    final p = currentProduct;
    p.stock++;
    p.totalRestocked++;
    _recordEvent(EventType.restock);
    _streamController.add(p);
  }

  void reset() {
    final p = currentProduct;
    p.stock = maxStock;
    _recordEvent(EventType.reset);
    _streamController.add(p);
  }

  void dispose() {
    _streamController.close();
  }

  void _recordEvent(EventType type) {
    recentEvents.insert(
      0,
      StockEvent(
        type: type,
        stockAfter: currentProduct.stock,
        timestamp: DateTime.now(),
      ),
    );
    if (recentEvents.length > 6) recentEvents.removeLast();
  }
}
