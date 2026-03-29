class Article {
  final int id;
  final String nom;
  final String description;
  final String categorie;
  final double prix;
  final String imagePath; // Chemin vers l'image réelle

  Article({
    required this.id,
    required this.nom,
    required this.description,
    required this.categorie,
    required this.prix,
    required this.imagePath,
  });
}