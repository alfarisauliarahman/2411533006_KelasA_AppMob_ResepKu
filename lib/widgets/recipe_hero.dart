import 'package:flutter/material.dart';

/// Hero untuk foto resep. Tag selalu dibuat di satu tempat agar foto
/// di daftar, grid, dan detail memakai tag yang sama untuk resep yang sama.
class RecipeHero extends StatelessWidget {
  const RecipeHero({super.key, required this.recipeId, required this.child});

  final int recipeId;
  final Widget child;

  static String tagFor(int recipeId) => 'recipe-image-$recipeId';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(recipeId),
      // Yang "terbang" adalah foto dari halaman asal yang sudah tampil,
      // bukan foto detail yang mungkin belum selesai dimuat.
      flightShuttleBuilder:
          (
            flightContext,
            animation,
            direction,
            fromHeroContext,
            toHeroContext,
          ) => (fromHeroContext.widget as Hero).child,
      child: child,
    );
  }
}
