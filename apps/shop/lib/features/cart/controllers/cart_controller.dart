import 'package:get/get.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';

/// Placeholder for the cart (next batch): screens call [addToCart] and show [isAvailable]. The real controller keeps this
/// API and calls PUT `shop('/stores/{storeId}/cart/items/{itemId}')` `{quantity}` (1–99, needs login + membership).
class CartController extends GetxController {
  /// false until the cart exists: the add-to-cart button is disabled with the "coming next" note.
  bool get isAvailable => false;

  /// Returns true when the item was added.
  Future<bool> addToCart(
    String storeId,
    ItemModel item, {
    int quantity = 1,
  }) async => false;
}
