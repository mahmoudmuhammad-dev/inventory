enum UserRole { admin, staff }

class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final String? jobTitle;
  final String? employeeId;
  final double totalSales;
  final int totalItems;
  final int memberYear;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.isActive = true,
    required this.createdAt,
    this.jobTitle,
    this.employeeId,
    this.totalSales = 0,
    this.totalItems = 0,
    this.memberYear = 2024,
  });

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    bool? isActive,
    DateTime? createdAt,
    String? jobTitle,
    String? employeeId,
    double? totalSales,
    int? totalItems,
    int? memberYear,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      jobTitle: jobTitle ?? this.jobTitle,
      employeeId: employeeId ?? this.employeeId,
      totalSales: totalSales ?? this.totalSales,
      totalItems: totalItems ?? this.totalItems,
      memberYear: memberYear ?? this.memberYear,
    );
  }

  bool get isAdmin => role == UserRole.admin;
}

class AdminPermissions {
  static bool canAddUser(AppUser user) => user.isAdmin;
  static bool canDeleteUser(AppUser user) => user.isAdmin;
  static bool canChangeUserRole(AppUser user) => user.isAdmin;
  static bool canViewAnalytics(AppUser user) => user.isAdmin;
  static bool canExportReports(AppUser user) => user.isAdmin;
  static bool canManageCategories(AppUser user) => user.isAdmin;
  static bool canManageSuppliers(AppUser user) => true;
  static bool canEditProduct(AppUser user) => true;
  static bool canDeleteProduct(AppUser user) => user.isAdmin;
  static bool canRestock(AppUser user) => true;
  static bool canSell(AppUser user) => true;
}
