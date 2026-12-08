import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/yuni_models.dart';
import '../services/rust_fast_client.dart';

/// Pure Supabase data layer for Hardware Marketplace, Bookings, Orders & Storage.
class GearService {
  const GearService();

  Future<({
    List<GearItem> items,
    List<GearBooking> bookings,
    List<GearOrder> orders,
  })> fetchAll(SupabaseClient sb) async {
    final itemRows = await sb
        .from('gear_items')
        .select()
        .order('created_at', ascending: false);

    final items = (itemRows as List).map((r) {
      return GearItem(
        id: r['id'] as String,
        ownerId: r['owner_id'] as String? ?? '',
        ownerName: r['owner_name'] as String? ?? 'High Privilege',
        name: r['name'] as String? ?? 'Hardware Kit',
        description: r['description'] as String? ?? '',
        imageUrl: r['image_url'] as String?,
        pickupPlace: r['pickup_place'] as String? ?? 'MIIT Lab',
        rentPointsPerDay: (r['rent_points_per_day'] as num?)?.toInt() ?? 10,
        rentMmkPerDay: (r['rent_mmk_per_day'] as num?)?.toInt() ?? 1000,
        buyPriceMmk: (r['buy_price_mmk'] as num?)?.toInt() ?? 0,
        buyPoints: (r['buy_points'] as num?)?.toInt() ?? 0,
        stockQty: (r['stock_qty'] as num?)?.toInt() ?? 0,
        isForRent: r['is_for_rent'] as bool? ?? true,
        isForBuy: r['is_for_buy'] as bool? ?? false,
      );
    }).toList();

    final nameById = {for (final i in items) i.id: i.name};

    final bookingRows = await sb
        .from('gear_bookings')
        .select()
        .order('created_at', ascending: false);

    final bookings = (bookingRows as List).map((r) {
      final gid = r['gear_id'] as String;
      return GearBooking(
        id: r['id'] as String,
        gearId: gid,
        gearName: nameById[gid] ?? 'Hardware Kit',
        studentId: r['student_id'] as String? ?? '',
        studentName: r['student_name'] as String? ?? 'Student',
        startDate: DateTime.tryParse(r['start_date']?.toString() ?? '') ??
            DateTime.now(),
        endDate: DateTime.tryParse(r['end_date']?.toString() ?? '') ??
            DateTime.now(),
        days: (r['days'] as num?)?.toInt() ?? 1,
        totalPoints: (r['total_points'] as num?)?.toInt() ?? 0,
        totalMmk: (r['total_mmk'] as num?)?.toInt() ?? 0,
        paymentMethod: r['payment_method'] as String? ?? 'points',
        status: r['status'] as String? ?? 'confirmed',
      );
    }).toList();

    final orderRows = await sb
        .from('gear_orders')
        .select()
        .order('created_at', ascending: false);

    final orders = (orderRows as List).map((r) {
      final gid = r['gear_id'] as String;
      return GearOrder(
        id: r['id'] as String,
        gearId: gid,
        gearName: nameById[gid] ?? 'Hardware Kit',
        buyerId: r['buyer_id'] as String? ?? '',
        buyerName: r['buyer_name'] as String? ?? 'Student',
        qty: (r['qty'] as num?)?.toInt() ?? 1,
        totalMmk: (r['total_mmk'] as num?)?.toInt() ?? 0,
        totalPoints: (r['total_points'] as num?)?.toInt() ?? 0,
        paymentMethod: r['payment_method'] as String? ?? 'mmk',
        status: r['status'] as String? ?? 'pending',
      );
    }).toList();

    return (items: items, bookings: bookings, orders: orders);
  }

  Future<String?> uploadImage(
    SupabaseClient sb,
    Uint8List bytes,
    String fileName,
  ) async {
    final fastUrl = await RustFastClient.instance.uploadMedia(
      bytes,
      bucket: 'gear-photos',
      maxDim: 960,
    );
    if (fastUrl != null) return fastUrl;
    final cleanName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        'uploads/${DateTime.now().millisecondsSinceEpoch}_$cleanName';
    await sb.storage.from('gear-photos').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return sb.storage.from('gear-photos').getPublicUrl(path);
  }

  Future<void> createListing(
    SupabaseClient sb, {
    required String ownerId,
    required String ownerName,
    required String name,
    required String description,
    required String pickupPlace,
    required int rentPointsPerDay,
    required int rentMmkPerDay,
    required int buyPriceMmk,
    int buyPoints = 0,
    required int stockQty,
    required bool isForRent,
    required bool isForBuy,
    String? imageUrl,
  }) async {
    await sb.from('gear_items').insert({
      'owner_id': ownerId,
      'owner_name': ownerName,
      'name': name.trim(),
      'description': description.trim(),
      'pickup_place': pickupPlace.trim(),
      'rent_points_per_day': rentPointsPerDay,
      'rent_mmk_per_day': rentMmkPerDay,
      'buy_price_mmk': buyPriceMmk,
      'buy_points': buyPoints,
      'stock_qty': stockQty,
      'is_for_rent': isForRent,
      'is_for_buy': isForBuy,
      'image_url': imageUrl,
    });
  }

  Future<void> updateStock(SupabaseClient sb, String gearId, int stockQty) async {
    await sb
        .from('gear_items')
        .update({'stock_qty': stockQty}).eq('id', gearId);
  }

  Future<void> updateListing(
    SupabaseClient sb,
    String gearId, {
    required String name,
    required String description,
    required String pickupPlace,
    required int rentPointsPerDay,
    required int rentMmkPerDay,
    required int buyPriceMmk,
    int buyPoints = 0,
    required int stockQty,
    required bool isForRent,
    required bool isForBuy,
    String? imageUrl,
  }) async {
    await sb.from('gear_items').update({
      'name': name.trim(),
      'description': description.trim(),
      'pickup_place': pickupPlace.trim(),
      'rent_points_per_day': rentPointsPerDay,
      'rent_mmk_per_day': rentMmkPerDay,
      'buy_price_mmk': buyPriceMmk,
      'buy_points': buyPoints,
      'stock_qty': stockQty,
      'is_for_rent': isForRent,
      'is_for_buy': isForBuy,
      if (imageUrl != null) 'image_url': imageUrl,
    }).eq('id', gearId);
  }

  Future<void> deleteListing(SupabaseClient sb, String gearId) async {
    await sb.from('gear_items').delete().eq('id', gearId);
  }

  Future<void> bookGear(
    SupabaseClient sb, {
    required String gearId,
    required String studentId,
    required String studentName,
    required DateTime startDate,
    required DateTime endDate,
    required int days,
    required int totalPoints,
    required int totalMmk,
    required String paymentMethod,
    required String idempotencyKey,
  }) async {
    await sb.rpc('book_gear', params: {
      'p_gear_id': gearId,
      'p_student_id': studentId,
      'p_student_name': studentName,
      'p_start_date': startDate.toIso8601String().split('T').first,
      'p_end_date': endDate.toIso8601String().split('T').first,
      'p_days': days,
      'p_total_points': totalPoints,
      'p_total_mmk': totalMmk,
      'p_payment_method': paymentMethod,
      'p_idempotency_key': idempotencyKey,
    });
  }

  Future<void> buyGear(
    SupabaseClient sb, {
    required String gearId,
    required String buyerId,
    required String buyerName,
    required int qty,
    required int totalMmk,
    String paymentMethod = 'mmk',
    int totalPoints = 0,
    required String idempotencyKey,
  }) async {
    await sb.rpc('buy_gear', params: {
      'p_gear_id': gearId,
      'p_buyer_id': buyerId,
      'p_buyer_name': buyerName,
      'p_qty': qty,
      'p_total_mmk': totalMmk,
      'p_idempotency_key': idempotencyKey,
      'p_payment_method': paymentMethod,
      'p_total_points': totalPoints,
    });
  }

  Future<void> setOrderStatus(
    SupabaseClient sb,
    String orderId,
    String status,
  ) async {
    await sb.rpc('set_order_status', params: {
      'p_order_id': orderId,
      'p_new_status': status,
    });
  }

  Future<void> buyGearWithPoints(
    SupabaseClient sb, {
    required GearItem item,
    required String buyerId,
    required String buyerName,
    required int qty,
    required int totalPoints,
    required int buyerNewPoints,
    required String idempotencyKey,
  }) async {
    await sb.from('gear_orders').insert({
      'gear_id': item.id,
      'gear_name': item.name,
      'buyer_id': buyerId,
      'buyer_name': buyerName,
      'qty': qty,
      'total_mmk': 0,
      'status': 'paid',
    });
    final nextStock = (item.stockQty - qty).clamp(0, 9999);
    await sb.from('gear_items').update({'stock_qty': nextStock}).eq('id', item.id);
    await sb.from('profiles').update({'points': buyerNewPoints}).eq('id', buyerId);
    if (item.ownerId.isNotEmpty && item.ownerId != buyerId) {
      final ownerRow = await sb
          .from('profiles')
          .select('points')
          .eq('id', item.ownerId)
          .maybeSingle();
      final ownerPts = (ownerRow?['points'] as num?)?.toInt() ?? 0;
      await sb
          .from('profiles')
          .update({'points': ownerPts + totalPoints})
          .eq('id', item.ownerId);
    }
  }

  Future<void> setBookingStatus(
    SupabaseClient sb,
    String bookingId,
    String status,
  ) async {
    await sb.rpc('set_booking_status', params: {
      'p_booking_id': bookingId,
      'p_new_status': status,
    });
  }
}
