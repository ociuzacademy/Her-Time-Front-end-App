class Product {
  final int id;
   final String name;
  final String categoryname;
  final String image;
  final String price;
  final int quantity;
  final String description;

  Product({
    required this.id,
    required this.categoryname,
    required this.name,
    required this.image,
    required this.price,
    required this.quantity,
    required this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      categoryname: json['category_name'],
      name: json['name'],
      image: json['image'],
      price: json['price'],
      quantity: json['quantity'],
      description: json['description'],
    );
  }
}
