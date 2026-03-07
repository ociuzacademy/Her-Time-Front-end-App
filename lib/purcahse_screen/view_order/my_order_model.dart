class MyOrder {
  final String productImage;
  final String product;
  final int quantity;
  final double totalPrice;
  final String? paymentType;
  final String? paymentStatus;

  MyOrder({
    required this.productImage,
    required this.product,
    required this.quantity,
    required this.totalPrice,
    this.paymentType,
    this.paymentStatus,
  });

  factory MyOrder.fromJson(Map<String, dynamic> json) {
    return MyOrder(
      productImage: json['product_image'] ?? '',
      product: json['product'] ?? '',
      quantity: json['quantity'] ?? 0,
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      paymentType: json['payment_type'],
      paymentStatus: json['payment_status'],
    );
  }
}
