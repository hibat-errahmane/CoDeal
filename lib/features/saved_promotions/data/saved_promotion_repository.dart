import 'package:sqflite/sqflite.dart';

import 'package:codeal/core/database/database_helper.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';

class SavedPromotionRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<void> savePromotion(PromotionModel promotion, String userId) async {
    final db = await _databaseHelper.database;

    await db.insert('saved_promotions', {
      'promotion_id': promotion.id,
      'user_id': userId,
      'title': promotion.title,
      'seller_id': promotion.sellerId,
      'description': promotion.description,
      'category': promotion.category,
      'condition': promotion.condition,
      'image': promotion.image,
      'seller': promotion.seller,
      'city': promotion.city,
      'wilaya': promotion.wilaya,
      'delivery': promotion.delivery,
      'base_price': promotion.basePrice,
      'saved_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // SELECT: Retrieve saved promotions for one user.
  Future<List<Map<String, dynamic>>> getSavedPromotions(String userId) async {
    final db = await _databaseHelper.database;

    return await db.query(
      'saved_promotions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'saved_at DESC',
    );
  }

  // DELETE: Remove a saved promotion.
  Future<int> removePromotion(String promotionId, String userId) async {
    final db = await _databaseHelper.database;

    return await db.delete(
      'saved_promotions',
      where: 'promotion_id = ? AND user_id = ?',
      whereArgs: [promotionId, userId],
    );
  }

  // CHECK: Verify whether a promotion is already saved.
  Future<bool> isPromotionSaved(String promotionId, String userId) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'saved_promotions',
      columns: ['promotion_id'],
      where: 'promotion_id = ? AND user_id = ?',
      whereArgs: [promotionId, userId],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}
