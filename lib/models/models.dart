class Product {
  final String id;
  final String name;
  final String sku;
  final String? model;
  final String? country;
  final String category;
  final double costPrice;
  final double sellingPrice;
  final int quantity;
  final String? description;
  final String? imageUrl;
  final String supplier;
  final DateTime? lastRestockDate;

  const Product({
    required this.id,
    required this.name,
    required this.sku,
    this.model,
    this.country,
    required this.category,
    required this.costPrice,
    required this.sellingPrice,
    required this.quantity,
    this.description,
    this.imageUrl,
    this.supplier = '',
    this.lastRestockDate,
  });

  StockStatus get stockStatus {
    if (quantity == 0) return StockStatus.outOfStock;
    if (quantity <= 5) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  Product copyWith({
    String? id,
    String? name,
    String? sku,
    String? model,
    String? country,
    String? category,
    double? costPrice,
    double? sellingPrice,
    int? quantity,
    String? description,
    String? imageUrl,
    String? supplier,
    DateTime? lastRestockDate,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      model: model ?? this.model,
      country: country ?? this.country,
      category: category ?? this.category,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      supplier: supplier ?? this.supplier,
      lastRestockDate: lastRestockDate ?? this.lastRestockDate,
    );
  }
}

enum StockStatus { inStock, lowStock, outOfStock }

class ActivityLog {
  final String id;
  final ActivityType type;
  final String productName;
  final int quantity;
  final double? price;
  final double? profit;
  final String? performedBy;
  final DateTime timestamp;

  const ActivityLog({
    required this.id,
    required this.type,
    required this.productName,
    required this.quantity,
    this.price,
    this.profit,
    this.performedBy,
    required this.timestamp,
  });
}

enum ActivityType { sale, restock, adjustment, audit }

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.sellingPrice * quantity;
}

class Supplier {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? whatsapp;
  final String paymentMethod;
  final bool isActive;

  const Supplier({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.whatsapp,
    this.paymentMethod = 'Cash On Delivery',
    this.isActive = true,
  });
}

class Category {
  final String id;
  final String name;
  final int color;
  final String? description;
  final String? imageUrl;
  int itemCount;

  Category({
    required this.id,
    required this.name,
    required this.color,
    this.description,
    this.imageUrl,
    this.itemCount = 0,
  });
}

class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime time;
  bool isRead;
  bool isArchived;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
    this.isArchived = false,
  });
}

enum NotificationType { lowStock, newOrder, restock, system, delivery }
