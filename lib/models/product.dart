class Product {
  final String name;
  final String category;
  final String sku;
  final List<String> imageUrls;
  final double price;
  int stock;
  int totalSold;
  int totalRestocked;

  Product({
    required this.name,
    required this.category,
    required this.sku,
    required this.imageUrls,
    required this.price,
    required this.stock,
    this.totalSold = 0,
    this.totalRestocked = 0,
  });
}
