import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

/// Places orders (via the `place_order` SQL function) and loads order history.
/// Put at lib/services/order_service.dart
class OrderService {
  OrderService._();
  static final OrderService instance = OrderService._();

  final SupabaseClient _db = Supabase.instance.client;

  /// Turns the signed-in user's cart rows into an order and empties the cart.
  /// Returns the new order's uuid. Throws if the cart is empty / not signed in.
  Future<String> placeOrder({
    required String shippingAddress,
    required String paymentMethod,
    double shippingFee = 5.00,
  }) async {
    final id = await _db.rpc('place_order', params: {
      'p_shipping_address': shippingAddress,
      'p_payment_method': paymentMethod,
      'p_shipping_fee': shippingFee,
    });
    return id as String;
  }

  Future<List<Order>> fetchOrders() async {
    final rows = await _db
        .from('orders')
        .select('*, order_items(*), order_tracking_steps(*)')
        .order('created_at', ascending: false);

    return rows.map<Order>((r) {
      final steps = List<Map<String, dynamic>>.from(r['order_tracking_steps'] ?? [])
        ..sort((a, b) => (a['step_order'] as int).compareTo(b['step_order'] as int));

      return Order(
        id: r['order_number'] as String,
        date: DateTime.parse(r['created_at'] as String),
        status: OrderStatus.values.byName(r['status'] as String),
        shippingAddress: r['shipping_address'] as String,
        paymentMethod: r['payment_method'] as String,
        items: List<Map<String, dynamic>>.from(r['order_items'] ?? [])
            .map((i) => OrderItem(
                  name: i['name'] as String,
                  imagePath: i['image_path'] as String,
                  price: (i['price'] as num).toDouble(),
                  quantity: i['quantity'] as int,
                ))
            .toList(),
        trackingSteps: steps
            .map((s) => TrackingStep(
                  title: s['title'] as String,
                  subtitle: s['subtitle'] as String?,
                  isComplete: s['is_complete'] as bool,
                ))
            .toList(),
      );
    }).toList();
  }

  /// Cancel an order that is still ongoing (allowed by the RLS policy).
  Future<void> cancelOrder(String orderNumber) {
    return _db
        .from('orders')
        .update({'status': 'cancelled'})
        .eq('order_number', orderNumber);
  }
}