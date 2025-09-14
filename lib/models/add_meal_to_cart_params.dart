class AddMealToCartParams {
  int? id;
  num? quantity;
  num? price;

  AddMealToCartParams({
    this.id,
    this.quantity,
    this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quantity': quantity,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddMealToCartParams &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'AddMealToCartParams(id: $id, quantity: $quantity, price: $price)';
  }

}
