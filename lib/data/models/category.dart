import 'package:flutter/cupertino.dart';

import '../../core/theme/colors.dart';

/// Spending categories. Each has a display label, an icon and the pastel tile
/// colour painted behind that icon.
///
/// The enum name is what gets stored, so never rename a value; add new ones
/// instead.
enum Category {
  /// Restaurants, food delivery, cafes.
  food('Food', CupertinoIcons.cart_fill, NazarColors.peach),

  /// Groceries and daily essentials (milk, vegetables).
  groceries('Groceries', CupertinoIcons.bag_fill, NazarColors.peach),

  /// Online and offline shopping.
  shopping('Shopping', CupertinoIcons.bag, NazarColors.lavender),

  /// Cabs, trains, flights, metro.
  travel('Travel', CupertinoIcons.car_fill, NazarColors.sky),

  /// Petrol and diesel.
  fuel('Fuel', CupertinoIcons.drop_fill, NazarColors.sky),

  /// Electricity, phone, internet, rent, subscriptions.
  bills('Bills', CupertinoIcons.doc_text_fill, NazarColors.butter),

  /// Medicines, doctors, insurance.
  health('Health', CupertinoIcons.heart_fill, NazarColors.lavender),

  /// Movies, games, outings.
  entertainment('Fun', CupertinoIcons.film_fill, NazarColors.lavender),

  /// Money sent to people.
  transfer(
    'Transfers',
    CupertinoIcons.arrow_right_arrow_left,
    NazarColors.neutralTile,
  ),

  /// Anything not yet categorised.
  other('Other', CupertinoIcons.circle_grid_3x3_fill, NazarColors.neutralTile);

  const Category(this.label, this.icon, this.tileColor);

  /// Human-readable name shown in the UI.
  final String label;

  /// Icon shown on the category tile.
  final IconData icon;

  /// Pastel background for the category tile.
  final Color tileColor;
}
