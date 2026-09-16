# Projet de synthèse : fuite de données

## Présentation

Ce projet a été réalisé dans le cadre du cours sur les bases de données NoSQL. Le scénario est simple : une entreprise découvre qu'un fichier confidentiel a été copié puis envoyé à l'extérieur. Le projet demande de jouer le rôle de l'analyste et de retrouver le responsable en interrogeant les journaux stockés dans une base MySQL nommée `fuitedonnees`.

Le dépôt contient l'énoncé du projet et le script SQL qui prépare la base. Le script crée les tables `Service`, `Employe`, `Incident`, `Badge`, `AccesBatiment`, `ConnexionVPN`, `AccesFichier`, `EmailSortant` et `Verification`, puis il insère les données de l'enquête.

## Contenu

1. `fuite_donnees.sql` : script complet à exécuter dans MySQL.
2. `docs/Projet_Fuite_De_Donnees.pdf` : énoncé avec les six étapes de l'enquête.

## Utilisation

1. Ouvrir MySQL Workbench et se connecter au serveur local.
2. Ouvrir `fuite_donnees.sql` et exécuter tout le script. Attention, le script recrée la base `fuitedonnees` à chaque fois.
3. Lire l'énoncé pour suivre les étapes dans l'ordre.
4. Écrire les requêtes SQL pour retrouver l'incident, le fichier copié, les personnes entrées après 20 h, l'auteur de la copie, le destinataire du courriel et le complice interne.
5. Vérifier chaque réponse avec la table `Verification`. Les réponses y sont stockées sous forme de hash SHA2, donc on ne peut pas les lire directement.

## Remarque

Le script ne contient pas les réponses de l'enquête. Le travail demandé consiste à écrire soi-même les requêtes et à valider chaque étape avec la table `Verification`.
