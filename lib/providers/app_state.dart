import 'package:flutter/material.dart';
import '../models/models.dart';
import '../models/user_roles.dart';

class AppState extends ChangeNotifier {
  // Theme
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  // Language
  Locale _locale = const Locale('en');
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  void toggleLanguage() {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
  }

  // Current User
  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  void setUser(AppUser user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Users (Admin manages these)
  List<AppUser> _users = [
    AppUser(
      id: '1',
      name: 'Tamer Elgayer',
      email: 'tamer@mzony.com',
      phone: '+1 (555) 019-2834',
      role: UserRole.admin,
      jobTitle: 'Inventory Manager',
      employeeId: '#8829-M',
      totalSales: 42500,
      totalItems: 1204,
      memberYear: 2021,
      createdAt: DateTime(2021, 1, 1),
    ),
    AppUser(
      id: '2',
      name: 'Sara Ahmed',
      email: 'sara@mzony.com',
      phone: '+1 (555) 123-4567',
      role: UserRole.staff,
      jobTitle: 'Sales Staff',
      employeeId: '#1234-S',
      totalSales: 12000,
      totalItems: 340,
      memberYear: 2023,
      createdAt: DateTime(2023, 3, 15),
    ),
    AppUser(
      id: '3',
      name: 'Mohamed Ali',
      email: 'mohamed@mzony.com',
      phone: '+1 (555) 987-6543',
      role: UserRole.staff,
      jobTitle: 'Stock Manager',
      employeeId: '#5678-S',
      totalSales: 8500,
      totalItems: 210,
      memberYear: 2023,
      createdAt: DateTime(2023, 6, 1),
    ),
  ];

  List<AppUser> get users => List.unmodifiable(_users);

  void addUser(AppUser user) {
    if (!isAdmin) return;
    _users.add(user);
    notifyListeners();
  }

  void deleteUser(String userId) {
    if (!isAdmin) return;
    _users.removeWhere((u) => u.id == userId);
    notifyListeners();
  }

  void changeUserRole(String userId, UserRole newRole) {
    if (!isAdmin) return;
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(role: newRole);
      notifyListeners();
    }
  }

  void toggleUserStatus(String userId) {
    if (!isAdmin) return;
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(isActive: !_users[idx].isActive);
      notifyListeners();
    }
  }

  // Products
  List<Product> _products = [
    Product(
      id: '1', name: 'Leather Messenger', sku: 'LMB-001',
      category: 'Bags', costPrice: 85, sellingPrice: 134.99,
      quantity: 7, supplier: 'Luxury Series',
      description: 'Premium leather messenger bag, spacious interior, adjustable strap.',
    ),
    Product(
      id: '2', name: 'Apple Watch SE', sku: '220-Y',
      category: 'Electronics', costPrice: 180, sellingPrice: 249,
      quantity: 2, supplier: 'Tech Distro',
    ),
    Product(
      id: '3', name: 'Hario V60 Kit', sku: '301-B',
      category: 'Brew Supply', costPrice: 28, sellingPrice: 45.50,
      quantity: 24,
    ),
    Product(
      id: '4', name: 'Oak Dining Chair', sku: '440-C',
      category: 'Furniture', costPrice: 110, sellingPrice: 180,
      quantity: 6,
    ),
    Product(
      id: '5', name: 'Ceramic Vase', sku: '502-A',
      category: 'Artisan Home', costPrice: 18, sellingPrice: 32,
      quantity: 66,
    ),
    Product(
      id: '6', name: 'Ethiopian Roast', sku: 'e04-R',
      category: 'Bean Source', costPrice: 10, sellingPrice: 18.50,
      quantity: 64,
    ),
    Product(
      id: '7', name: 'Brake Pads', sku: 'BP-001',
      category: 'Auto Parts', costPrice: 22, sellingPrice: 35,
      quantity: 50, supplier: 'AutoParts Inc.',
    ),
    Product(
      id: '8', name: 'Air Filter', sku: 'AF-003',
      category: 'Auto Parts', costPrice: 8, sellingPrice: 15,
      quantity: 3,
    ),
  ];

  List<Product> get products => List.unmodifiable(_products);

  List<Product> get lowStockProducts =>
      _products.where((p) => p.stockStatus == StockStatus.lowStock).toList();

  void addProduct(Product product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(Product product) {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx != -1) {
      _products[idx] = product;
      notifyListeners();
    }
  }

  void deleteProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  void restockProduct(String productId, int quantity) {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      _products[idx] = _products[idx].copyWith(
        quantity: _products[idx].quantity + quantity,
      );
      _activityLogs.insert(0, ActivityLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: ActivityType.restock,
        productName: _products[idx].name,
        quantity: quantity,
        price: _products[idx].costPrice,
        performedBy: _currentUser?.name,
        timestamp: DateTime.now(),
      ));
      notifyListeners();
    }
  }

  // Cart
  List<CartItem> _cart = [];
  List<CartItem> get cart => List.unmodifiable(_cart);

  double get cartTotal =>
      _cart.fold(0, (sum, item) => sum + item.total);

  void addToCart(Product product) {
    final idx = _cart.indexWhere((i) => i.product.id == product.id);
    if (idx != -1) {
      _cart[idx].quantity++;
    } else {
      _cart.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((i) => i.product.id == productId);
    notifyListeners();
  }

  void updateCartQty(String productId, int qty) {
    final idx = _cart.indexWhere((i) => i.product.id == productId);
    if (idx != -1) {
      if (qty <= 0) {
        _cart.removeAt(idx);
      } else {
        _cart[idx].quantity = qty;
      }
      notifyListeners();
    }
  }

  void confirmSale({double discount = 0}) {
    for (final item in _cart) {
      final pIdx = _products.indexWhere((p) => p.id == item.product.id);
      if (pIdx != -1) {
        _products[pIdx] = _products[pIdx].copyWith(
          quantity: _products[pIdx].quantity - item.quantity,
        );
        _activityLogs.insert(0, ActivityLog(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          type: ActivityType.sale,
          productName: item.product.name,
          quantity: item.quantity,
          price: item.product.sellingPrice,
          profit: (item.product.sellingPrice - item.product.costPrice) * item.quantity,
          performedBy: _currentUser?.name,
          timestamp: DateTime.now(),
        ));
      }
    }
    _salesToday += cartTotal - discount;
    _totalOrders++;
    _cart.clear();
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // Activity Logs
  List<ActivityLog> _activityLogs = [
    ActivityLog(
      id: '1', type: ActivityType.restock,
      productName: 'Air Filters', quantity: 20,
      performedBy: 'Ahmed', timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
    ActivityLog(
      id: '2', type: ActivityType.sale,
      productName: 'Order #1024', quantity: 1,
      price: 45.50, profit: 17.50,
      performedBy: 'Alex', timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    ActivityLog(
      id: '3', type: ActivityType.adjustment,
      productName: 'Tire Category', quantity: 0,
      performedBy: 'Admin', timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  List<ActivityLog> get activityLogs => List.unmodifiable(_activityLogs);

  // Stats
  double _salesToday = 1250.00;
  int _totalOrders = 24;
  double get salesToday => _salesToday;
  int get totalOrders => _totalOrders;

  // Suppliers
  List<Supplier> _suppliers = [
    Supplier(id: '1', name: 'AutoParts Inc.', phone: '+1 555-1233', isActive: true),
    Supplier(id: '2', name: 'Green Gardens', phone: '+1 555-0198', isActive: true),
    Supplier(id: '3', name: 'Sony Electronics', phone: '+1 555-0888', isActive: true),
    Supplier(id: '4', name: 'MegaBuild Corp.', phone: '+1 555-8931', isActive: true),
    Supplier(id: '5', name: 'Zenith Supplies', phone: '+1 555-4420', isActive: true),
  ];

  List<Supplier> get suppliers => List.unmodifiable(_suppliers);

  void addSupplier(Supplier supplier) {
    _suppliers.add(supplier);
    notifyListeners();
  }

  // Categories
  List<Category> _categories = [
    Category(id: '1', name: 'Fluids', color: 0xFF2196F3, itemCount: 24),
    Category(id: '2', name: 'Body Parts', color: 0xFFE53935, itemCount: 16),
    Category(id: '3', name: 'Electronics', color: 0xFFFFC107, itemCount: 8),
    Category(id: '4', name: 'Wheels', color: 0xFF4CAF50, itemCount: 16),
    Category(id: '5', name: 'Engine', color: 0xFF9C27B0, itemCount: 9),
  ];

  List<Category> get categories => List.unmodifiable(_categories);

  void addCategory(Category category) {
    _categories.add(category);
    notifyListeners();
  }

  // Notifications
  List<AppNotification> _notifications = [
    AppNotification(
      id: '1', type: NotificationType.lowStock,
      title: 'Low Stock Alert', body: 'Rear bumper down to 3 units',
      time: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    AppNotification(
      id: '2', type: NotificationType.newOrder,
      title: 'New Order #402', body: 'Received for Front Grille',
      time: DateTime.now().subtract(const Duration(minutes: 43)),
    ),
    AppNotification(
      id: '3', type: NotificationType.restock,
      title: 'Restock Successful', body: 'Headlights added to inventory',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: true,
    ),
    AppNotification(
      id: '4', type: NotificationType.system,
      title: 'System Update', body: 'Inventory data synced successfully',
      time: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),
  ];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAllRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  // Currency
  String _currency = 'USD';
  String get currency => _currency;
  String get currencySymbol {
    switch (_currency) {
      case 'EGP': return 'ج.م';
      case 'SAR': return 'ر.س';
      case 'EUR': return '€';
      case 'JPY': return '¥';
      default: return '\$';
    }
  }

  void setCurrency(String currency) {
    _currency = currency;
    notifyListeners();
  }
}
