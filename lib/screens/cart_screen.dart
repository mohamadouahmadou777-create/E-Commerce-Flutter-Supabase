import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(title: const Text("Mon Panier")),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        // On écoute la table 'panier' et on joint les infos de 'produits'
        stream: supabase.from('panier').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final cartItems = snapshot.data!;
          if (cartItems.isEmpty) return const Center(child: Text("Votre panier est vide"));

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    // Note: Pour afficher le nom, il faudra faire une petite modif plus tard
                    // Pour l'instant, affichons l'ID du produit ajouté
                    return ListTile(
                      leading: const Icon(Icons.shopping_bag, color: Colors.deepPurple),
                      title: Text("Produit ID: ${item['produit_id']}"),
                      subtitle: Text("Quantité: ${item['quantite']}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await supabase.from('panier').delete().eq('id', item['id']);
                        },
                      ),
                    );
                  },
                ),
              ),
              _buildTotalSection(cartItems),
            ],
          );
        },
      ),
    );
  }

  // Section du bas pour le total et le paiement
  Widget _buildTotalSection(List<Map<String, dynamic>> items) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10)],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text("Calcul en cours...", style: TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              onPressed: () {
                // Ici on ajoutera la logique de paiement (Mobile Money)
              },
              child: const Text("PASSER LA COMMANDE", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}