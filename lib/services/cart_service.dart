import 'package:supabase_flutter/supabase_flutter.dart';

class CartService {
  final supabase = Supabase.instance.client;

  // Fonction pour ajouter un produit au panier dans la base de données
  Future<void> addToCart(int produitId) async {
    await supabase.from('panier').insert({
      'produit_id': produitId,
      'quantite': 1,
      // Note : Dans un vrai projet, on ajouterait l'ID de l'utilisateur ici
    });
  }

  // Fonction pour récupérer les articles du panier avec les infos du produit
  Future<List<Map<String, dynamic>>> getCartItems() async {
    // Cette requête récupère le panier ET les détails du produit associé
    return await supabase.from('panier').select('*, produits(*)');
  }
}