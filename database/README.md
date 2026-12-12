# Base de données — Projet E-commerce

## Technologies

- Flutter : Frontend
- Node.js : Backend
- Express.js : API REST proposée
- PostgreSQL : SGBD
- pgAdmin 4 : Administration de la base de données

## Configuration

- Base de données : projet_ecommerce
- Hôte : localhost
- Port : 5432
- Administrateur PostgreSQL : postgres
- Utilisateur du backend : ecommerce_app

## Installation

1. Installer PostgreSQL et pgAdmin 4.
2. Se connecter avec le compte postgres.
3. Créer la base de données projet_ecommerce.
4. Ouvrir Query Tool sur projet_ecommerce.
5. Exécuter les fichiers SQL dans l'ordre indiqué.
6. Définir un mot de passe pour ecommerce_app.
7. Configurer les variables d'environnement du backend.

## Scripts SQL

| Fichier | Description |
|---|---|
| 01_schema.sql | Création des 9 tables |
| 02_constraints_indexes.sql | Contraintes et index |
| 03_seed.sql | Catalogue initial |
| 04_functions.sql | Fonctions de gestion des commandes |
| 05_tests.sql | Tests automatisés |
| 06_permissions.sql | Utilisateur et permissions du backend |

Les scripts de création et d'insertion doivent être exécutés
sur une nouvelle base de données, dans l'ordre indiqué.

Le script de tests utilise ROLLBACK pour annuler les
modifications temporaires.

## Tables

| Table | Description |
|---|---|
| utilisateurs | Clients et administrateurs |
| categories | Catégories des produits |
| produits | Produits, prix, images et stock |
| couleurs | Couleurs disponibles |
| tailles | Tailles disponibles |
| produit_couleurs | Association produit-couleur |
| produit_tailles | Association produit-taille |
| commandes | Commandes et informations de livraison |
| lignes_commande | Produits commandés et personnalisations |

## Catalogue initial

- 4 T-shirts
- 8 Mugs
- 8 Sacs
- 8 couleurs
- 4 tailles
- 20 produits
- 440 unités en stock

Les prix sont exprimés en MAD.

## Fonctions PostgreSQL

### creer_commande

Paramètres :

- utilisateur_id : INTEGER
- nom_client : TEXT
- telephone : TEXT
- adresse : TEXT
- lignes : JSONB

Retour : identifiant INTEGER de la commande.

La fonction valide le panier, vérifie les disponibilités,
enregistre les lignes, déduit le stock et calcule le total.

Exemple de contenu JSON du panier :

[
  {
    "produit_id": 1,
    "quantite": 2,
    "couleur": "Noir",
    "taille": "M",
    "texte_personnalise": "Hello World",
    "image_personnalisee": null
  }
]

Les prix sont récupérés directement depuis PostgreSQL.

### calculer_total_commande

Paramètre : commande_id INTEGER.

Retour : total NUMERIC de la commande.

### modifier_statut_commande

Paramètres :

- commande_id : INTEGER
- nouveau_statut : VARCHAR

Retour : VOID.

Transitions autorisées :

En attente -> En préparation -> Expédiée -> Livrée

Une commande peut être annulée avant son expédition.

### annuler_commande

Paramètre : commande_id INTEGER.

Retour : VOID.

Annule une commande et restaure les quantités en stock.

Une deuxième annulation ne restaure pas le stock une
deuxième fois.

## Correspondance avec Flutter

| Modèle Flutter | Tables PostgreSQL |
|---|---|
| AppUser | utilisateurs |
| Produit | produits, categories, couleurs, tailles et associations |
| CartItem | Panier local puis lignes_commande |
| ShopOrder | commandes et lignes_commande |
| UserRole | utilisateurs.role |
| OrderStatus | commandes.statut |

Les identifiants numériques doivent être convertis en chaînes
lorsque les modèles Flutter attendent des String.

Les valeurs NUMERIC peuvent être retournées sous forme de
chaînes par le pilote pg. Le backend doit adapter leur format
au contrat JSON attendu par Flutter.

## Règles de gestion

- Un utilisateur possède un rôle client ou admin.
- Le stock est géré par produit.
- Les T-shirts possèdent des couleurs et des tailles.
- Les mugs et sacs possèdent une couleur fixe.
- Une commande appartient à un seul utilisateur.
- Une commande contient au moins une ligne.
- Une ligne conserve le prix original du produit.
- Le texte et l'image de personnalisation sont facultatifs.
- Les commandes annulées restent dans l'historique.
- Les commandes annulées ne sont pas réactivées.
- Les modifications du catalogue et de ses associations
  doivent être réalisées dans une transaction.
- Les mises à jour des associations doivent verrouiller
  le produit correspondant avant toute modification.

## Sécurité

Le backend utilise ecommerce_app et non postgres.

Les mots de passe doivent être hachés avec bcrypt ou Argon2id
avant leur insertion dans la base de données.

Les mots de passe et fichiers .env ne doivent jamais être
publiés sur GitHub.

Les requêtes SQL doivent être paramétrées.

L'identifiant du client doit provenir de la session
authentifiée et non directement du corps de la requête.

Les clients ne peuvent consulter que leurs propres commandes.

Les opérations administratives nécessitent le rôle admin.

Les comptes clients sont créés avec le rôle client par défaut.
La création des comptes administrateurs nécessite une
opération sécurisée effectuée par un administrateur PostgreSQL.

Les commandes doivent être créées et modifiées uniquement
via les fonctions PostgreSQL prévues.

Le backend doit vérifier les rôles et ne jamais exposer
les mots de passe hachés dans les réponses API.

## Gestion des images

Les images du catalogue initial utilisent les chemins
assets/images/produits/ de Flutter.

Le backend doit conserver la distinction entre :

- Image du produit.
- Image ajoutée par un administrateur.
- Image de personnalisation du client.

Les nouvelles images seront stockées sous forme de fichiers,
avec leur chemin ou URL enregistré dans PostgreSQL.

Le système de stockage et la validation des fichiers
seront définis pendant l'intégration du backend.

## Tests

Le fichier 05_tests.sql contient 18 tests portant notamment sur :

- Création des commandes.
- Calcul du total.
- Déduction du stock.
- Validation des quantités.
- Validation des couleurs et tailles.
- Personnalisation.
- Annulation des commandes.
- Restauration du stock.
- Conservation des prix historiques.
- Annulation des modifications en cas d'erreur.

Résultat confirmé pendant le développement : 18/18 tests.

Les tests de concurrence, des permissions du backend,
de sécurité de l'API et d'intégration Flutter restent à réaliser.

## État du projet

La structure PostgreSQL, le catalogue initial et les
fonctions principales sont implémentés.

Le développement de l'API Node.js et la connexion avec
Flutter constituent la prochaine phase du projet.
